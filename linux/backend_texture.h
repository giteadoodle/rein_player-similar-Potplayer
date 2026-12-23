#ifndef REIN_PLAYER_BACKEND_TEXTURE_H_
#define REIN_PLAYER_BACKEND_TEXTURE_H_

#include <flutter_linux/flutter_linux.h>

G_BEGIN_DECLS

G_DECLARE_FINAL_TYPE(BackendTexture,
                     backend_texture,
                     BACKEND,
                     TEXTURE,
                     FlPixelBufferTexture)

BackendTexture* backend_texture_new();

void backend_texture_set_pixels(BackendTexture* texture,
                                const uint8_t* pixels,
                                uint32_t width,
                                uint32_t height);

G_END_DECLS

#endif  // REIN_PLAYER_BACKEND_TEXTURE_H_
