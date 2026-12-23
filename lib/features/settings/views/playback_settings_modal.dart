import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/player_frame/controller/fullscreen_overlay_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:rein_player/utils/localization/tr_args.dart';

class PlaybackSettingsModal extends StatefulWidget {
  const PlaybackSettingsModal({super.key});

  @override
  State<PlaybackSettingsModal> createState() => _PlaybackSettingsModalState();
}

class _PlaybackSettingsModalState extends State<PlaybackSettingsModal> {
  late RepeatPlaybackMode _repeatMode;
  late bool _shufflePlayback;
  late double _speedStep;
  late bool _keepSpeedChanges;
  late bool _showThumbnailPreview;
  late bool _showSeekTime;
  late bool _showBookmarkMarkers;
  late bool _pauseWhenSeeking;
  late bool _hideCursor;

  @override
  void initState() {
    super.initState();
    final settings = SettingsController.to.settings;
    _repeatMode = settings.repeatPlaybackMode;
    _shufflePlayback = settings.shufflePlaybackMode;
    _speedStep = settings.playbackSpeedStep;
    _keepSpeedChanges = settings.keepPlaybackSpeedChanges;
    _showThumbnailPreview = settings.showThumbnailPreviewOnNavBar;
    _showSeekTime = settings.showTimeInfoOnTooltip;
    _showBookmarkMarkers = settings.showBookmarkMarkers;
    _pauseWhenSeeking = settings.pauseWhenSeekingWithMouse;
    _hideCursor = settings.hideCursorInFullscreen;
  }

  Future<void> _save() async {
    await SettingsController.to.updatePlaybackPreferences(
      repeatPlaybackMode: _repeatMode,
      shufflePlaybackMode: _shufflePlayback,
      playbackSpeedStep: _speedStep,
      keepPlaybackSpeedChanges: _keepSpeedChanges,
      showThumbnailPreviewOnNavBar: _showThumbnailPreview,
      showTimeInfoOnTooltip: _showSeekTime,
      showBookmarkMarkers: _showBookmarkMarkers,
      pauseWhenSeekingWithMouse: _pauseWhenSeeking,
      hideCursorInFullscreen: _hideCursor,
    );
    AlbumContentController.to.setShufflePlaybackMode(_shufflePlayback);
    FullscreenOverlayController.to.setCursorHidingEnabled(_hideCursor);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(LocaleKeys.menuPlaybackSettings.tr),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<RepeatPlaybackMode>(
                initialValue: _repeatMode,
                decoration: InputDecoration(
                  labelText: LocaleKeys.menuRepeatPlayback.tr,
                ),
                items: [
                  DropdownMenuItem(
                    value: RepeatPlaybackMode.disabled,
                    child: Text(LocaleKeys.menuRepeatDisabled.tr),
                  ),
                  DropdownMenuItem(
                    value: RepeatPlaybackMode.repeatPlaylist,
                    child: Text(LocaleKeys.menuRepeatPlaylist.tr),
                  ),
                  DropdownMenuItem(
                    value: RepeatPlaybackMode.repeatItem,
                    child: Text(LocaleKeys.menuRepeatItem.tr),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _repeatMode = value);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<double>(
                initialValue: _speedStep,
                decoration: InputDecoration(
                  labelText: LocaleKeys.menuPlaybackSpeedStep.tr,
                ),
                items: const [0.05, 0.1, 0.25, 0.5]
                    .map(
                      (step) => DropdownMenuItem(
                        value: step,
                        child: Text('${step.toStringAsFixed(2)}x'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _speedStep = value);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(LocaleKeys.menuShufflePlayback.tr),
                value: _shufflePlayback,
                onChanged: (value) => setState(() => _shufflePlayback = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(LocaleKeys.menuKeepPlaybackSpeedChanges.tr),
                value: _keepSpeedChanges,
                onChanged: (value) => setState(() => _keepSpeedChanges = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(LocaleKeys.menuShowThumbnailPreview.tr),
                value: _showThumbnailPreview,
                onChanged: (value) =>
                    setState(() => _showThumbnailPreview = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(LocaleKeys.menuShowSeekTime.tr),
                value: _showSeekTime,
                onChanged: (value) => setState(() => _showSeekTime = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(LocaleKeys.menuShowBookmarkMarkers.tr),
                value: _showBookmarkMarkers,
                onChanged: (value) =>
                    setState(() => _showBookmarkMarkers = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(LocaleKeys.menuPauseWhenSeeking.tr),
                value: _pauseWhenSeeking,
                onChanged: (value) => setState(() => _pauseWhenSeeking = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(LocaleKeys.menuHideCursorFullscreen.tr),
                value: _hideCursor,
                onChanged: (value) => setState(() => _hideCursor = value),
              ),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(LocaleKeys.playbackUnavailableFeatures.tr),
                subtitle: Text(
                  LocaleKeys.playbackUnavailableFeaturesInfo.trArgsFmt([
                    SettingsController.to.settings.playbackBackend.name,
                  ]),
                ),
                children: [
                  if (SettingsController.to.settings.playbackBackend !=
                      PlaybackBackendKind.mpv)
                    ListTile(
                      enabled: false,
                      leading: const Icon(Icons.info_outline),
                      title: Text(
                        LocaleKeys.playbackChapterNavigationUnavailable.tr,
                      ),
                    ),
                  ListTile(
                    enabled: false,
                    leading: const Icon(Icons.info_outline),
                    title: Text(LocaleKeys.playbackSeamlessUnavailable.tr),
                  ),
                  ListTile(
                    enabled: false,
                    leading: const Icon(Icons.info_outline),
                    title: Text(LocaleKeys.playbackTimeStretchUnavailable.tr),
                  ),
                  ListTile(
                    enabled: false,
                    leading: const Icon(Icons.info_outline),
                    title: Text(LocaleKeys.playbackScreenSaverUnavailable.tr),
                  ),
                  ListTile(
                    enabled: false,
                    leading: const Icon(Icons.info_outline),
                    title: Text(
                      LocaleKeys.playbackWindowControlsUnavailable.tr,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(LocaleKeys.cancel.tr),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(LocaleKeys.confirm.tr),
        ),
      ],
    );
  }
}
