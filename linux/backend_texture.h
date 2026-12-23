#ifndef RUNNER_BACKEND_TEXTURE_H_
#define RUNNER_BACKEND_TEXTURE_H_

#include <flutter_linux/flutter_linux.h>

void backend_texture_register(FlTextureRegistrar* registrar);
int64_t backend_texture_id();
void backend_texture_update(
    const uint8_t* pixels,
    uint32_t width,
    uint32_t height);

#endif
