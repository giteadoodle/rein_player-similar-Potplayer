import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/localization/app_languages.dart';
import 'package:rein_player/core/playback_backend.dart';

class Settings {
  bool isSubtitleEnabled;
  PlaylistType playlistType;
  DoubleClickAction doubleClickAction;
  PlaylistLoadBehavior playlistLoadBehavior;
  PlaylistEndBehavior playlistEndBehavior;
  RepeatPlaybackMode repeatPlaybackMode;
  bool shufflePlaybackMode;
  double playbackSpeedStep;
  double playbackSpeed;
  bool keepPlaybackSpeedChanges;
  bool showThumbnailPreviewOnNavBar;
  bool showTimeInfoOnTooltip;
  bool showBookmarkMarkers;
  bool pauseWhenSeekingWithMouse;
  bool hideCursorInFullscreen;
  PlaybackBackendKind playbackBackend;
  double videoBrightness;
  double videoContrast;
  double videoSaturation;
  double videoHue;
  int captureArea1X;
  int captureArea1Y;
  int captureArea1Width;
  int captureArea1Height;
  int captureArea2X;
  int captureArea2Y;
  int captureArea2Width;
  int captureArea2Height;
  String captureOutputDirectory;
  AppLanguage language;

  Settings({
    this.isSubtitleEnabled = true,
    this.playlistType = PlaylistType.defaultPlaylistType,
    this.doubleClickAction = DoubleClickAction.toggleWindowSize,
    this.playlistLoadBehavior = PlaylistLoadBehavior.clearAndReplace,
    this.playlistEndBehavior = PlaylistEndBehavior.showHomeScreen,
    this.repeatPlaybackMode = RepeatPlaybackMode.disabled,
    this.shufflePlaybackMode = false,
    this.playbackSpeedStep = 0.1,
    this.playbackSpeed = 1,
    this.keepPlaybackSpeedChanges = true,
    this.showThumbnailPreviewOnNavBar = true,
    this.showTimeInfoOnTooltip = true,
    this.showBookmarkMarkers = true,
    this.pauseWhenSeekingWithMouse = false,
    this.hideCursorInFullscreen = true,
    this.playbackBackend = PlaybackBackendKind.mpv,
    this.videoBrightness = 0,
    this.videoContrast = 0,
    this.videoSaturation = 0,
    this.videoHue = 0,
    this.captureArea1X = 0,
    this.captureArea1Y = 0,
    this.captureArea1Width = 0,
    this.captureArea1Height = 0,
    this.captureArea2X = 0,
    this.captureArea2Y = 0,
    this.captureArea2Width = 0,
    this.captureArea2Height = 0,
    this.captureOutputDirectory = '',
    this.language = AppLanguage.english,
  });

  factory Settings.fromJson(Map<String, dynamic> json) {
    PlaylistType savedPlaylistType = PlaylistType.values.byName(
        json[RpKeysConstants.playlistTypeStorageKey] ??
            PlaylistType.defaultPlaylistType.name);

    DoubleClickAction savedDoubleClickAction = DoubleClickAction.values.byName(
        json[RpKeysConstants.doubleClickActionKey] ??
            DoubleClickAction.toggleWindowSize.name);

    PlaylistLoadBehavior savedPlaylistLoadBehavior = PlaylistLoadBehavior.values
        .byName(json[RpKeysConstants.playlistLoadBehaviorKey] ??
            PlaylistLoadBehavior.clearAndReplace.name);

    PlaylistEndBehavior savedPlaylistEndBehavior = PlaylistEndBehavior.values
        .byName(json[RpKeysConstants.playlistEndBehaviorKey] ??
            PlaylistEndBehavior.showHomeScreen.name);

    RepeatPlaybackMode savedRepeatPlaybackMode = RepeatPlaybackMode.values
        .byName(json[RpKeysConstants.repeatPlaybackModeKey] ??
            RepeatPlaybackMode.disabled.name);

    PlaybackBackendKind savedPlaybackBackend = PlaybackBackendKind.values
        .byName(json[RpKeysConstants.playbackBackendKey] ??
            PlaybackBackendKind.mpv.name);

    return Settings(
      isSubtitleEnabled:
          json[RpKeysConstants.subtitleEnabledStorageKey] as bool? ?? false,
      playlistType: savedPlaylistType,
      doubleClickAction: savedDoubleClickAction,
      playlistLoadBehavior: savedPlaylistLoadBehavior,
      playlistEndBehavior: savedPlaylistEndBehavior,
      repeatPlaybackMode: savedRepeatPlaybackMode,
      shufflePlaybackMode:
          json[RpKeysConstants.shufflePlaybackModeKey] as bool? ?? false,
      playbackSpeedStep:
          (json[RpKeysConstants.playbackSpeedStepKey] as num?)?.toDouble() ??
              0.1,
      playbackSpeed:
          (json[RpKeysConstants.playbackSpeedKey] as num?)?.toDouble() ?? 1,
      keepPlaybackSpeedChanges:
          json[RpKeysConstants.keepPlaybackSpeedChangesKey] as bool? ?? true,
      showThumbnailPreviewOnNavBar:
          json[RpKeysConstants.showThumbnailPreviewOnNavBarKey] as bool? ??
              true,
      showTimeInfoOnTooltip:
          json[RpKeysConstants.showTimeInfoOnTooltipKey] as bool? ?? true,
      showBookmarkMarkers:
          json[RpKeysConstants.showBookmarkMarkersKey] as bool? ?? true,
      pauseWhenSeekingWithMouse:
          json[RpKeysConstants.pauseWhenSeekingWithMouseKey] as bool? ?? false,
      hideCursorInFullscreen:
          json[RpKeysConstants.hideCursorInFullscreenKey] as bool? ?? true,
      playbackBackend: savedPlaybackBackend,
      videoBrightness:
          (json[RpKeysConstants.videoBrightnessKey] as num?)?.toDouble() ?? 0,
      videoContrast:
          (json[RpKeysConstants.videoContrastKey] as num?)?.toDouble() ?? 0,
      videoSaturation:
          (json[RpKeysConstants.videoSaturationKey] as num?)?.toDouble() ?? 0,
      videoHue: (json[RpKeysConstants.videoHueKey] as num?)?.toDouble() ?? 0,
      captureArea1X:
          (json[RpKeysConstants.captureArea1XKey] as num?)?.toInt() ?? 0,
      captureArea1Y:
          (json[RpKeysConstants.captureArea1YKey] as num?)?.toInt() ?? 0,
      captureArea1Width:
          (json[RpKeysConstants.captureArea1WidthKey] as num?)?.toInt() ?? 0,
      captureArea1Height:
          (json[RpKeysConstants.captureArea1HeightKey] as num?)?.toInt() ?? 0,
      captureArea2X:
          (json[RpKeysConstants.captureArea2XKey] as num?)?.toInt() ?? 0,
      captureArea2Y:
          (json[RpKeysConstants.captureArea2YKey] as num?)?.toInt() ?? 0,
      captureArea2Width:
          (json[RpKeysConstants.captureArea2WidthKey] as num?)?.toInt() ?? 0,
      captureArea2Height:
          (json[RpKeysConstants.captureArea2HeightKey] as num?)?.toInt() ?? 0,
      captureOutputDirectory:
          json[RpKeysConstants.captureOutputDirectoryKey] as String? ?? '',
      language:
          AppLanguage.fromCode(json[RpKeysConstants.languageKey] as String?),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      RpKeysConstants.subtitleEnabledStorageKey: isSubtitleEnabled,
      RpKeysConstants.playlistTypeStorageKey: playlistType.name,
      RpKeysConstants.doubleClickActionKey: doubleClickAction.name,
      RpKeysConstants.playlistLoadBehaviorKey: playlistLoadBehavior.name,
      RpKeysConstants.playlistEndBehaviorKey: playlistEndBehavior.name,
      RpKeysConstants.repeatPlaybackModeKey: repeatPlaybackMode.name,
      RpKeysConstants.shufflePlaybackModeKey: shufflePlaybackMode,
      RpKeysConstants.playbackSpeedStepKey: playbackSpeedStep,
      RpKeysConstants.playbackSpeedKey: playbackSpeed,
      RpKeysConstants.keepPlaybackSpeedChangesKey: keepPlaybackSpeedChanges,
      RpKeysConstants.showThumbnailPreviewOnNavBarKey:
          showThumbnailPreviewOnNavBar,
      RpKeysConstants.showTimeInfoOnTooltipKey: showTimeInfoOnTooltip,
      RpKeysConstants.showBookmarkMarkersKey: showBookmarkMarkers,
      RpKeysConstants.pauseWhenSeekingWithMouseKey: pauseWhenSeekingWithMouse,
      RpKeysConstants.hideCursorInFullscreenKey: hideCursorInFullscreen,
      RpKeysConstants.playbackBackendKey: playbackBackend.name,
      RpKeysConstants.videoBrightnessKey: videoBrightness,
      RpKeysConstants.videoContrastKey: videoContrast,
      RpKeysConstants.videoSaturationKey: videoSaturation,
      RpKeysConstants.videoHueKey: videoHue,
      RpKeysConstants.captureArea1XKey: captureArea1X,
      RpKeysConstants.captureArea1YKey: captureArea1Y,
      RpKeysConstants.captureArea1WidthKey: captureArea1Width,
      RpKeysConstants.captureArea1HeightKey: captureArea1Height,
      RpKeysConstants.captureArea2XKey: captureArea2X,
      RpKeysConstants.captureArea2YKey: captureArea2Y,
      RpKeysConstants.captureArea2WidthKey: captureArea2Width,
      RpKeysConstants.captureArea2HeightKey: captureArea2Height,
      RpKeysConstants.captureOutputDirectoryKey: captureOutputDirectory,
      RpKeysConstants.languageKey: language.code,
    };
  }

  Map<String, dynamic> defaultSettings() {
    return toJson();
  }
}
