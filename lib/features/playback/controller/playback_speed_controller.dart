import 'dart:async';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/core/video_player.dart';

class PlaybackSpeedController extends GetxController {
  static PlaybackSpeedController get to => Get.find();

  static const double minimumSpeed = 0.25;
  static const double maximumSpeed = 4.0;

  final Rx<double> currentSpeed = 1.0.obs;

  final RxBool showOverlay = false.obs;

  Timer? _overlayTimer;

  @override
  void onInit() {
    super.onInit();
    final settings = SettingsController.to.settings;
    currentSpeed.value =
        settings.keepPlaybackSpeedChanges ? settings.playbackSpeed : 1.0;
  }

  void increaseSpeed() {
    updateSpeed(
        currentSpeed.value + SettingsController.to.settings.playbackSpeedStep);
  }

  void decreaseSpeed() {
    updateSpeed(
        currentSpeed.value - SettingsController.to.settings.playbackSpeedStep);
  }

  void updateSpeed(double speed) {
    final normalizedSpeed = ((speed * 100).round() / 100)
        .clamp(minimumSpeed, maximumSpeed)
        .toDouble();
    currentSpeed.value = normalizedSpeed;
    unawaited(SettingsController.to.updatePlaybackSpeed(normalizedSpeed));
    unawaited(applyCurrentSpeed());

    showOverlay.value = true;

    _overlayTimer?.cancel();
    _overlayTimer = Timer(const Duration(seconds: 2), () {
      showOverlay.value = false;
    });
  }

  Future<void> applyCurrentSpeed() async {
    if (SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv) {
      await VideoPlayer.getInstance.player.setRate(currentSpeed.value);
    } else {
      if (!NativePlaybackBackendController.to.hasOpenedMedia) return;
      await NativePlaybackBackendController.to.setRate(currentSpeed.value);
    }
  }

  String get speedText => '${currentSpeed.value}x';

  @override
  void onClose() {
    _overlayTimer?.cancel();
    super.onClose();
  }
}
