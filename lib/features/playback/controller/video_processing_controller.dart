import 'dart:async';

import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';

class VideoProcessingController extends GetxController {
  static VideoProcessingController get to => Get.find();

  final brightness = 0.0.obs;
  final contrast = 0.0.obs;
  final saturation = 0.0.obs;
  final hue = 0.0.obs;

  Timer? _applyTimer;

  @override
  void onInit() {
    super.onInit();
    final settings = SettingsController.to.settings;
    brightness.value = settings.videoBrightness;
    contrast.value = settings.videoContrast;
    saturation.value = settings.videoSaturation;
    hue.value = settings.videoHue;
    unawaited(applyToActiveBackend());
  }

  void updateValues({
    double? brightness,
    double? contrast,
    double? saturation,
    double? hue,
  }) {
    if (brightness != null) this.brightness.value = brightness;
    if (contrast != null) this.contrast.value = contrast;
    if (saturation != null) this.saturation.value = saturation;
    if (hue != null) this.hue.value = hue;
    _applyTimer?.cancel();
    _applyTimer = Timer(
      const Duration(milliseconds: 40),
      () => unawaited(applyToActiveBackend()),
    );
  }

  Future<void> save() async {
    final settings = SettingsController.to;
    await settings.updateVideoProcessing(
      brightness: brightness.value,
      contrast: contrast.value,
      saturation: saturation.value,
      hue: hue.value,
    );
    await applyToActiveBackend();
  }

  Future<void> reset() async {
    updateValues(brightness: 0, contrast: 0, saturation: 0, hue: 0);
    _applyTimer?.cancel();
    await save();
  }

  Future<void> applyToActiveBackend() async {
    try {
      if (SettingsController.to.settings.playbackBackend ==
          PlaybackBackendKind.mpv) {
        final player = VideoPlayer.getInstance;
        await player.setProperty(
            'brightness', brightness.value.round().toString());
        await player.setProperty('contrast', contrast.value.round().toString());
        await player.setProperty(
          'saturation',
          saturation.value.round().toString(),
        );
        await player.setProperty('hue', hue.value.round().toString());
      } else {
        await NativePlaybackBackendController.to.setVideoProperties(
          brightness: brightness.value,
          contrast: contrast.value,
          saturation: saturation.value,
          hue: hue.value,
        );
      }
    } catch (error) {
      RpSnackbar.error(message: 'Could not apply video adjustments: $error');
    }
  }

  @override
  void onClose() {
    _applyTimer?.cancel();
    super.onClose();
  }
}
