#ifndef REIN_PLAYER_BACKEND_PLUGIN_H_
#define REIN_PLAYER_BACKEND_PLUGIN_H_

#include <flutter_linux/flutter_linux.h>

G_BEGIN_DECLS

void rein_player_backend_plugin_register_with_registrar(
    FlPluginRegistrar* registrar);

G_END_DECLS

#endif  // REIN_PLAYER_BACKEND_PLUGIN_H_
