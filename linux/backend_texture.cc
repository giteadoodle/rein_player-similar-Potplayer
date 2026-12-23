#include "backend_texture.h"

#include <algorithm>
#include <mutex>
#include <vector>

struct _ReinPlayerPixelBufferTexture {
  FlPixelBufferTexture parent_instance;
};

typedef struct _ReinPlayerPixelBufferTexture ReinPlayerPixelBufferTexture;
typedef struct _ReinPlayerPixelBufferTextureClass {
  FlPixelBufferTextureClass parent_class;
} ReinPlayerPixelBufferTextureClass;

GType rein_player_pixel_buffer_texture_get_type();
static void rein_player_pixel_buffer_texture_init(
    ReinPlayerPixelBufferTexture* self);
static void rein_player_pixel_buffer_texture_class_init(
    ReinPlayerPixelBufferTextureClass* klass);

namespace {

std::mutex g_texture_mutex;
std::vector<uint8_t> g_texture_pixels;
uint32_t g_texture_width = 0;
uint32_t g_texture_height = 0;
FlTextureRegistrar* g_texture_registrar = nullptr;
ReinPlayerPixelBufferTexture* g_texture = nullptr;
int64_t g_texture_id = -1;

gboolean copy_pixels(
    FlPixelBufferTexture* texture,
    const uint8_t** out_buffer,
    uint32_t* width,
    uint32_t* height,
    GError** error) {
  std::lock_guard<std::mutex> lock(g_texture_mutex);
  if (g_texture_pixels.empty() ||
      g_texture_width == 0 ||
      g_texture_height == 0) {
    g_texture_width = 320;
    g_texture_height = 180;
    g_texture_pixels.assign(
        static_cast<size_t>(g_texture_width) *
            g_texture_height * 4,
        0);
  }
  *out_buffer = g_texture_pixels.data();
  *width = g_texture_width;
  *height = g_texture_height;
  return TRUE;
}

}  // namespace

static void rein_player_pixel_buffer_texture_init(
    ReinPlayerPixelBufferTexture* self) {}

static void rein_player_pixel_buffer_texture_class_init(
    ReinPlayerPixelBufferTextureClass* klass) {
  FL_PIXEL_BUFFER_TEXTURE_CLASS(klass)->copy_pixels = copy_pixels;
}

GType rein_player_pixel_buffer_texture_get_type() {
  static GType type = 0;
  if (type == 0) {
    GTypeInfo info = {
        sizeof(ReinPlayerPixelBufferTextureClass),
        nullptr,
        nullptr,
        reinterpret_cast<GClassInitFunc>(
            rein_player_pixel_buffer_texture_class_init),
        nullptr,
        nullptr,
        sizeof(ReinPlayerPixelBufferTexture),
        0,
        reinterpret_cast<GInstanceInitFunc>(
            rein_player_pixel_buffer_texture_init),
        nullptr,
    };
    type = g_type_register_static(
        fl_pixel_buffer_texture_get_type(),
        "ReinPlayerPixelBufferTexture",
        &info,
        static_cast<GTypeFlags>(0));
  }
  return type;
}

void backend_texture_register(FlTextureRegistrar* registrar) {
  g_return_if_fail(registrar != nullptr);
  g_texture_registrar = registrar;
  g_texture =
      G_TYPE_CHECK_INSTANCE_CAST(
          g_object_new(
              rein_player_pixel_buffer_texture_get_type(),
              nullptr),
          rein_player_pixel_buffer_texture_get_type(),
          ReinPlayerPixelBufferTexture);
  if (!fl_texture_registrar_register_texture(
          registrar,
          FL_TEXTURE(g_texture))) {
    g_clear_object(&g_texture);
    g_texture_id = -1;
    return;
  }
  g_texture_id =
      fl_texture_get_id(FL_TEXTURE(g_texture));
}

int64_t backend_texture_id() {
  return g_texture_id;
}

void backend_texture_update(
    const uint8_t* pixels,
    uint32_t width,
    uint32_t height) {
  if (pixels == nullptr || width == 0 || height == 0) return;
  const size_t size =
      static_cast<size_t>(width) * height * 4;
  {
    std::lock_guard<std::mutex> lock(g_texture_mutex);
    g_texture_pixels.assign(pixels, pixels + size);
    g_texture_width = width;
    g_texture_height = height;
  }
  if (g_texture_registrar != nullptr && g_texture != nullptr) {
    fl_texture_registrar_mark_texture_frame_available(
        g_texture_registrar,
        FL_TEXTURE(g_texture));
  }
}
