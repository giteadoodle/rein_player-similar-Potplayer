#include "backend_texture.h"

#include <array>
#include <mutex>
#include <vector>

struct TextureFrameState {
  std::mutex mutex;
  std::array<std::vector<uint8_t>, 2> buffers;
  uint32_t width = 0;
  uint32_t height = 0;
  size_t active_buffer = 0;
};

struct _BackendTexture {
  FlPixelBufferTexture parent_instance;
  TextureFrameState* frame_state;
};

G_DEFINE_TYPE(BackendTexture,
              backend_texture,
              fl_pixel_buffer_texture_get_type())

static gboolean backend_texture_copy_pixels(FlPixelBufferTexture* texture,
                                            const uint8_t** buffer,
                                            uint32_t* width,
                                            uint32_t* height,
                                            GError** error) {
  static_cast<void>(error);
  auto* self = BACKEND_TEXTURE(texture);
  std::lock_guard<std::mutex> lock(self->frame_state->mutex);

  const auto& pixels =
      self->frame_state->buffers[self->frame_state->active_buffer];
  if (pixels.empty()) {
    return FALSE;
  }

  *buffer = pixels.data();
  *width = self->frame_state->width;
  *height = self->frame_state->height;
  return TRUE;
}

static void backend_texture_finalize(GObject* object) {
  auto* self = BACKEND_TEXTURE(object);
  delete self->frame_state;
  self->frame_state = nullptr;
  G_OBJECT_CLASS(backend_texture_parent_class)->finalize(object);
}

static void backend_texture_class_init(BackendTextureClass* klass) {
  FL_PIXEL_BUFFER_TEXTURE_CLASS(klass)->copy_pixels =
      backend_texture_copy_pixels;
  G_OBJECT_CLASS(klass)->finalize = backend_texture_finalize;
}

static void backend_texture_init(BackendTexture* self) {
  self->frame_state = new TextureFrameState();
}

BackendTexture* backend_texture_new() {
  return BACKEND_TEXTURE(g_object_new(backend_texture_get_type(), nullptr));
}

void backend_texture_set_pixels(BackendTexture* texture,
                                const uint8_t* pixels,
                                uint32_t width,
                                uint32_t height) {
  g_return_if_fail(BACKEND_IS_TEXTURE(texture));
  g_return_if_fail(pixels != nullptr);
  g_return_if_fail(width > 0 && height > 0);
  if (width > G_MAXUINT / 4 ||
      height > G_MAXSIZE / (static_cast<size_t>(width) * 4)) {
    return;
  }

  const size_t byte_count = static_cast<size_t>(width) * height * 4;
  auto* state = texture->frame_state;
  std::lock_guard<std::mutex> lock(state->mutex);
  const size_t next_buffer = 1 - state->active_buffer;
  auto& destination = state->buffers[next_buffer];
  destination.assign(pixels, pixels + byte_count);
  state->width = width;
  state->height = height;
  state->active_buffer = next_buffer;
}
