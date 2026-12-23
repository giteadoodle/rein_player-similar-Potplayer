#include "rein_player_backend_plugin.h"

#include "backend_texture.h"
#include <gst/gst.h>
#include <gst/app/gstappsink.h>
#include <vlc/vlc.h>

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>
#include <unistd.h>

namespace {

enum class NativeBackend {
  kMpv,
  kGStreamer,
  kVlc,
};

NativeBackend g_backend = NativeBackend::kMpv;
GstElement* g_gst_pipeline = nullptr;
libvlc_instance_t* g_vlc_instance = nullptr;
libvlc_media_player_t* g_vlc_player = nullptr;
std::vector<uint8_t> g_vlc_pixels;
uint32_t g_vlc_width = 640;
uint32_t g_vlc_height = 360;

unsigned vlc_video_setup(
    void** opaque,
    char* chroma,
    unsigned* width,
    unsigned* height,
    unsigned* pitches,
    unsigned* lines) {
  memcpy(chroma, "RV32", 4);
  g_vlc_width = *width;
  g_vlc_height = *height;
  pitches[0] = g_vlc_width * 4;
  lines[0] = g_vlc_height;
  g_vlc_pixels.assign(
      static_cast<size_t>(g_vlc_width) *
          g_vlc_height * 4,
      0);
  *opaque = &g_vlc_pixels;
  return 1;
}

void* vlc_video_lock(
    void* opaque,
    void** planes) {
  std::vector<uint8_t>* pixels =
      static_cast<std::vector<uint8_t>*>(opaque);
  if (pixels == nullptr) return nullptr;
  planes[0] = pixels->data();
  return pixels;
}

void vlc_video_unlock(
    void* opaque,
    void* picture,
    void* const* planes) {}

void vlc_video_display(
    void* opaque,
    void* picture) {
  if (g_vlc_pixels.empty()) return;
  backend_texture_update(
      g_vlc_pixels.data(),
      g_vlc_width,
      g_vlc_height);
}

std::string file_uri_from_location(const std::string& location) {
  if (location.rfind("http://", 0) == 0 ||
      location.rfind("https://", 0) == 0 ||
      location.rfind("file://", 0) == 0 ||
      location.rfind("rtmp://", 0) == 0) {
    return location;
  }
  g_autofree gchar* uri =
      g_filename_to_uri(location.c_str(), nullptr, nullptr);
  if (uri != nullptr) {
    return std::string(uri);
  }
  return "file://" + location;
}

void stop_native_backend() {
  if (g_gst_pipeline != nullptr) {
    gst_element_set_state(g_gst_pipeline, GST_STATE_NULL);
    gst_object_unref(g_gst_pipeline);
    g_gst_pipeline = nullptr;
  }
  if (g_vlc_player != nullptr) {
    libvlc_media_player_stop(g_vlc_player);
    libvlc_media_player_release(g_vlc_player);
    g_vlc_player = nullptr;
  }
  if (g_vlc_instance != nullptr) {
    libvlc_release(g_vlc_instance);
    g_vlc_instance = nullptr;
  }
}

gboolean gst_init_once() {
  static gboolean initialized = FALSE;
  if (!initialized) {
    initialized = gst_is_initialized() ? TRUE : gst_init_check(nullptr, nullptr, nullptr);
  }
  return initialized;
}

FlValue* get_backend_position() {
  double seconds = 0;
  if (g_backend == NativeBackend::kGStreamer &&
      g_gst_pipeline != nullptr) {
    gint64 position = 0;
    if (gst_element_query_position(
            g_gst_pipeline, GST_FORMAT_TIME, &position)) {
      seconds = static_cast<double>(position) / GST_SECOND;
    }
  } else if (g_backend == NativeBackend::kVlc &&
             g_vlc_player != nullptr) {
    seconds = static_cast<double>(libvlc_media_player_get_time(g_vlc_player)) /
              1000.0;
  }
  return fl_value_new_float(seconds);
}

FlValue* get_backend_duration() {
  double seconds = 0;
  if (g_backend == NativeBackend::kGStreamer &&
      g_gst_pipeline != nullptr) {
    gint64 duration = 0;
    if (gst_element_query_duration(
            g_gst_pipeline, GST_FORMAT_TIME, &duration)) {
      seconds = static_cast<double>(duration) / GST_SECOND;
    }
  } else if (g_backend == NativeBackend::kVlc &&
             g_vlc_player != nullptr) {
    seconds = static_cast<double>(
                  libvlc_media_player_get_length(g_vlc_player)) /
              1000.0;
  }
  return fl_value_new_float(seconds);
}

GstFlowReturn gst_new_sample(
    GstAppSink* sink,
    gpointer user_data) {
  GstSample* sample =
      gst_app_sink_try_pull_sample(sink, 0);
  if (sample == nullptr) return GST_FLOW_OK;
  GstCaps* caps = gst_sample_get_caps(sample);
  GstStructure* structure =
      caps != nullptr ? gst_caps_get_structure(caps, 0) : nullptr;
  gint width = 0;
  gint height = 0;
  if (structure != nullptr) {
    gst_structure_get_int(structure, "width", &width);
    gst_structure_get_int(structure, "height", &height);
  }
  GstBuffer* buffer = gst_sample_get_buffer(sample);
  GstMapInfo map;
  if (buffer != nullptr &&
      width > 0 &&
      height > 0 &&
      gst_buffer_map(buffer, &map, GST_MAP_READ)) {
    backend_texture_update(
        map.data,
        static_cast<uint32_t>(width),
        static_cast<uint32_t>(height));
    gst_buffer_unmap(buffer, &map);
  }
  gst_sample_unref(sample);
  return GST_FLOW_OK;
}

void handle_method_call(FlMethodChannel* channel,
                       FlMethodCall* method_call,
                       gpointer user_data) {
  g_autoptr(FlMethodResponse) response = nullptr;
  const gchar* method = fl_method_call_get_name(method_call);
  FlValue* arguments = fl_method_call_get_args(method_call);

  if (g_str_equal(method, "setBackend")) {
    const gchar* backend =
        arguments != nullptr ? fl_value_get_string(arguments) : nullptr;
    if (g_strcmp0(backend, "gstreamer") == 0) {
      g_backend = NativeBackend::kGStreamer;
    } else if (g_strcmp0(backend, "vlc") == 0) {
      g_backend = NativeBackend::kVlc;
    } else {
      g_backend = NativeBackend::kMpv;
    }
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else if (g_str_equal(method, "getTextureId")) {
    response = FL_METHOD_RESPONSE(
        fl_method_success_response_new(
            fl_value_new_int(backend_texture_id())));
  } else if (g_str_equal(method, "open")) {
    const gchar* location = nullptr;
    if (arguments != nullptr &&
        fl_value_get_type(arguments) == FL_VALUE_TYPE_MAP) {
      FlValue* location_value =
          fl_value_lookup_string(arguments, "location");
      if (location_value != nullptr) {
        location = fl_value_get_string(location_value);
      }
    }
    if (location == nullptr) {
      g_autoptr(FlMethodErrorResponse) error =
          fl_method_error_response_new(
              "invalid_location",
              "Media location is required",
              nullptr);
      response = FL_METHOD_RESPONSE(error);
    } else {
      stop_native_backend();
      std::string uri = file_uri_from_location(location);
      if (g_backend == NativeBackend::kGStreamer) {
        gst_init_once();
        std::string pipeline =
            "playbin uri=" + uri +
            " video-sink=\"appsink name=rein_sink "
            "caps=video/x-raw,format=RGBA "
            "emit-signals=true sync=true max-buffers=2 "
            "drop=true\" "
            "audio-sink=autoaudiosink";
        g_autoptr(GError) gst_error = nullptr;
        g_gst_pipeline =
            gst_parse_launch(pipeline.c_str(), &gst_error);
        if (g_gst_pipeline == nullptr) {
          g_autoptr(FlMethodErrorResponse) error =
              fl_method_error_response_new(
                  "gstreamer_error",
                  gst_error != nullptr ? gst_error->message
                                       : "Unable to create GStreamer pipeline",
                  nullptr);
          response = FL_METHOD_RESPONSE(error);
        } else {
          GstElement* sink =
              gst_bin_get_by_name(
                  GST_BIN(g_gst_pipeline),
                  "rein_sink");
          if (sink != nullptr) {
            g_signal_connect(
                sink,
                "new-sample",
                G_CALLBACK(gst_new_sample),
                nullptr);
            gst_object_unref(sink);
          }
          gst_element_set_state(g_gst_pipeline, GST_STATE_READY);
          response = FL_METHOD_RESPONSE(
              fl_method_success_response_new(nullptr));
        }
      } else if (g_backend == NativeBackend::kVlc) {
        g_vlc_instance = libvlc_new(0, nullptr);
        if (g_vlc_instance == nullptr) {
          g_autoptr(FlMethodErrorResponse) error =
              fl_method_error_response_new(
                  "vlc_error",
                  "Unable to initialize VLC",
                  nullptr);
          response = FL_METHOD_RESPONSE(error);
        } else {
          g_vlc_player =
              libvlc_media_player_new(g_vlc_instance);
          libvlc_video_set_callbacks(
              g_vlc_player,
              vlc_video_lock,
              vlc_video_unlock,
              vlc_video_display,
              &g_vlc_pixels);
          libvlc_video_set_format_callbacks(
              g_vlc_player,
              vlc_video_setup,
              nullptr);
          libvlc_media_t* media =
              libvlc_media_new_location(g_vlc_instance, uri.c_str());
          libvlc_media_player_set_media(g_vlc_player, media);
          libvlc_media_release(media);
          response = FL_METHOD_RESPONSE(
              fl_method_success_response_new(nullptr));
        }
      } else {
        response = FL_METHOD_RESPONSE(
            fl_method_success_response_new(nullptr));
      }
    }
  } else if (g_str_equal(method, "play")) {
    if (g_backend == NativeBackend::kGStreamer &&
        g_gst_pipeline != nullptr) {
      gst_element_set_state(g_gst_pipeline, GST_STATE_PLAYING);
    } else if (g_backend == NativeBackend::kVlc &&
               g_vlc_player != nullptr) {
      libvlc_media_player_play(g_vlc_player);
    }
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else if (g_str_equal(method, "pause")) {
    if (g_backend == NativeBackend::kGStreamer &&
        g_gst_pipeline != nullptr) {
      gst_element_set_state(g_gst_pipeline, GST_STATE_PAUSED);
    } else if (g_backend == NativeBackend::kVlc &&
               g_vlc_player != nullptr) {
      libvlc_media_player_pause(g_vlc_player);
    }
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else if (g_str_equal(method, "stop")) {
    stop_native_backend();
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else if (g_str_equal(method, "seek")) {
    double seconds = arguments != nullptr
                         ? fl_value_get_float(arguments)
                         : 0;
    if (g_backend == NativeBackend::kGStreamer &&
        g_gst_pipeline != nullptr) {
      gst_element_seek_simple(
          g_gst_pipeline,
          GST_FORMAT_TIME,
          static_cast<GstSeekFlags>(
              GST_SEEK_FLAG_FLUSH | GST_SEEK_FLAG_KEY_UNIT),
          static_cast<gint64>(seconds * GST_SECOND));
    } else if (g_backend == NativeBackend::kVlc &&
               g_vlc_player != nullptr) {
      libvlc_media_player_set_time(
          g_vlc_player,
          static_cast<libvlc_time_t>(seconds * 1000));
    }
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else if (g_str_equal(method, "setVolume")) {
    double volume = arguments != nullptr
                        ? fl_value_get_float(arguments)
                        : 0;
    if (g_backend == NativeBackend::kGStreamer &&
        g_gst_pipeline != nullptr) {
      gdouble gst_volume = volume < 0 ? 0 : (volume > 1 ? 1 : volume);
      g_object_set(g_gst_pipeline, "volume", gst_volume, nullptr);
    } else if (g_backend == NativeBackend::kVlc &&
               g_vlc_player != nullptr) {
      libvlc_audio_set_volume(
          g_vlc_player,
          static_cast<int>(volume * 100));
    }
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else if (g_str_equal(method, "setProperty")) {
    const gchar* name = nullptr;
    const gchar* value = nullptr;
    if (arguments != nullptr &&
        fl_value_get_type(arguments) == FL_VALUE_TYPE_MAP) {
      FlValue* name_value = fl_value_lookup_string(arguments, "name");
      FlValue* value_value = fl_value_lookup_string(arguments, "value");
      if (name_value != nullptr) name = fl_value_get_string(name_value);
      if (value_value != nullptr) value = fl_value_get_string(value_value);
    }
    if (g_backend == NativeBackend::kVlc &&
        g_vlc_player != nullptr &&
        name != nullptr &&
        value != nullptr) {
      const double numeric = g_ascii_strtod(value, nullptr);
      if (g_strcmp0(name, "subtitle-content") == 0) {
        char tmp[] = "/tmp/reinplayer-subtitle-XXXXXX.srt";
        int fd = mkstemps(tmp, 4);
        if (fd >= 0) {
          close(fd);
          g_file_set_contents(tmp, value, -1, nullptr);
          g_autofree gchar* uri =
              g_filename_to_uri(tmp, nullptr, nullptr);
          if (uri != nullptr) {
            libvlc_media_player_add_slave(
                g_vlc_player,
                libvlc_media_slave_type_subtitle,
                uri,
                true);
          }
        }
      } else if (g_strcmp0(name, "brightness") == 0) {
        libvlc_video_set_adjust_int(g_vlc_player, 0, 1);
        libvlc_video_set_adjust_float(g_vlc_player, 2, numeric);
      } else if (g_strcmp0(name, "contrast") == 0) {
        libvlc_video_set_adjust_int(g_vlc_player, 0, 1);
        libvlc_video_set_adjust_float(g_vlc_player, 1, numeric + 1);
      } else if (g_strcmp0(name, "saturation") == 0) {
        libvlc_video_set_adjust_int(g_vlc_player, 0, 1);
        libvlc_video_set_adjust_float(g_vlc_player, 4, numeric + 1);
      } else if (g_strcmp0(name, "hue") == 0) {
        libvlc_video_set_adjust_int(g_vlc_player, 0, 1);
        libvlc_video_set_adjust_float(g_vlc_player, 3, numeric);
      }
    } else if (g_backend == NativeBackend::kGStreamer &&
               g_gst_pipeline != nullptr &&
               name != nullptr &&
               value != nullptr) {
      if (g_strcmp0(name, "subtitle-content") == 0) {
        char tmp[] = "/tmp/reinplayer-subtitle-XXXXXX.srt";
        int fd = mkstemps(tmp, 4);
        if (fd >= 0) {
          close(fd);
          g_file_set_contents(tmp, value, -1, nullptr);
          g_autofree gchar* uri =
              g_filename_to_uri(tmp, nullptr, nullptr);
          if (uri != nullptr) {
            g_object_set(
                g_gst_pipeline,
                "suburi",
                uri,
                nullptr);
          }
        }
      } else if (g_strcmp0(name, "volume") == 0) {
        g_object_set(
            g_gst_pipeline,
            "volume",
            g_ascii_strtod(value, nullptr),
            nullptr);
      }
    }
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else if (g_str_equal(method, "getPosition")) {
    response = FL_METHOD_RESPONSE(
        fl_method_success_response_new(get_backend_position()));
  } else if (g_str_equal(method, "getDuration")) {
    response = FL_METHOD_RESPONSE(
        fl_method_success_response_new(get_backend_duration()));
  } else if (g_str_equal(method, "getPlaying")) {
    bool playing = false;
    if (g_backend == NativeBackend::kGStreamer &&
        g_gst_pipeline != nullptr) {
      GstState state;
      GstState pending;
      gst_element_get_state(
          g_gst_pipeline,
          &state,
          &pending,
          0);
      playing = state == GST_STATE_PLAYING;
    } else if (g_backend == NativeBackend::kVlc &&
               g_vlc_player != nullptr) {
      playing = libvlc_media_player_is_playing(g_vlc_player) == 1;
    }
    response = FL_METHOD_RESPONSE(
        fl_method_success_response_new(fl_value_new_bool(playing)));
  } else if (g_str_equal(method, "setBrightness") ||
             g_str_equal(method, "setContrast") ||
             g_str_equal(method, "setSaturation") ||
             g_str_equal(method, "setHue")) {
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else {
    g_autoptr(FlMethodErrorResponse) error =
        fl_method_error_response_new("not_implemented",
                                     "Native backend method is not implemented",
                                     nullptr);
    response = FL_METHOD_RESPONSE(error);
  }

  fl_method_call_respond(method_call, response, nullptr);
}

}  // namespace

void rein_player_backend_plugin_register_with_registrar(
    FlPluginRegistrar* registrar) {
  g_return_if_fail(FL_IS_PLUGIN_REGISTRAR(registrar));

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel = fl_method_channel_new(
      fl_plugin_registrar_get_messenger(registrar),
      "rein_player/backend",
      FL_METHOD_CODEC(codec));

  fl_method_channel_set_method_call_handler(
      channel, handle_method_call, nullptr, nullptr);

  FlTextureRegistrar* texture_registrar =
      fl_plugin_registrar_get_texture_registrar(registrar);
  backend_texture_register(texture_registrar);
}
