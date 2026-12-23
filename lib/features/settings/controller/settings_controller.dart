import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/app_languages.dart';

import '../../../utils/constants/rp_keys.dart';

class SettingsController extends GetxController {
  static SettingsController get to => Get.find();

  final storage = RpLocalStorage();

  late Settings settings;

  @override
  void onInit() async {
    super.onInit();

    final storedSettings = storage.readData(RpKeysConstants.settingsKey);
    dynamic settingsJson = storedSettings ?? (Settings()).defaultSettings();
    settings = Settings.fromJson(settingsJson);

    // Use the stored language when available, otherwise resolve the
    // closest supported device language for the initial launch.
    if (storedSettings == null ||
        storedSettings[RpKeysConstants.languageKey] == null) {
      settings.language = AppLanguage.fromDeviceLocale(Get.deviceLocale);
    }
    Get.updateLocale(settings.language.locale);
  }

  Future<void> updateLanguage(AppLanguage language) async {
    settings.language = language;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    Get.updateLocale(language.locale);
    update();
  }

  Future<void> updateDoubleClickAction(DoubleClickAction action) async {
    settings.doubleClickAction = action;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updatePlaylistLoadBehavior(PlaylistLoadBehavior behavior) async {
    settings.playlistLoadBehavior = behavior;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updatePlaylistEndBehavior(PlaylistEndBehavior behavior) async {
    settings.playlistEndBehavior = behavior;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updatePlaybackPreferences({
    RepeatPlaybackMode? repeatPlaybackMode,
    bool? shufflePlaybackMode,
    double? playbackSpeedStep,
    bool? keepPlaybackSpeedChanges,
    bool? showThumbnailPreviewOnNavBar,
    bool? showTimeInfoOnTooltip,
    bool? showBookmarkMarkers,
    bool? pauseWhenSeekingWithMouse,
    bool? hideCursorInFullscreen,
  }) async {
    if (repeatPlaybackMode != null) {
      settings.repeatPlaybackMode = repeatPlaybackMode;
    }
    if (shufflePlaybackMode != null) {
      settings.shufflePlaybackMode = shufflePlaybackMode;
    }
    if (playbackSpeedStep != null) {
      settings.playbackSpeedStep =
          playbackSpeedStep.clamp(0.05, 0.5).toDouble();
    }
    if (keepPlaybackSpeedChanges != null) {
      settings.keepPlaybackSpeedChanges = keepPlaybackSpeedChanges;
    }
    if (showThumbnailPreviewOnNavBar != null) {
      settings.showThumbnailPreviewOnNavBar = showThumbnailPreviewOnNavBar;
    }
    if (showTimeInfoOnTooltip != null) {
      settings.showTimeInfoOnTooltip = showTimeInfoOnTooltip;
    }
    if (showBookmarkMarkers != null) {
      settings.showBookmarkMarkers = showBookmarkMarkers;
    }
    if (pauseWhenSeekingWithMouse != null) {
      settings.pauseWhenSeekingWithMouse = pauseWhenSeekingWithMouse;
    }
    if (hideCursorInFullscreen != null) {
      settings.hideCursorInFullscreen = hideCursorInFullscreen;
    }
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updatePlaybackSpeed(double speed) async {
    if (!settings.keepPlaybackSpeedChanges) return;
    settings.playbackSpeed = speed.clamp(0.25, 4.0).toDouble();
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
  }

  Future<void> updatePlaybackBackend(PlaybackBackendKind backend) async {
    settings.playbackBackend = backend;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateVideoProcessing({
    required double brightness,
    required double contrast,
    required double saturation,
    required double hue,
  }) async {
    settings.videoBrightness = brightness;
    settings.videoContrast = contrast;
    settings.videoSaturation = saturation;
    settings.videoHue = hue;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }

  Future<void> updateCaptureSettings({
    required int area1X,
    required int area1Y,
    required int area1Width,
    required int area1Height,
    required int area2X,
    required int area2Y,
    required int area2Width,
    required int area2Height,
    required String outputDirectory,
  }) async {
    settings.captureArea1X = area1X;
    settings.captureArea1Y = area1Y;
    settings.captureArea1Width = area1Width;
    settings.captureArea1Height = area1Height;
    settings.captureArea2X = area2X;
    settings.captureArea2Y = area2Y;
    settings.captureArea2Width = area2Width;
    settings.captureArea2Height = area2Height;
    settings.captureOutputDirectory = outputDirectory;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
    update();
  }
}
