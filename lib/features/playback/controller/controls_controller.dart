import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/controller/playlist_controller.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';
import 'package:rein_player/features/settings/controller/seek_settings_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_sizes.dart';
import 'package:rein_player/utils/constants/rp_text.dart';
import 'package:rein_player/utils/helpers/duration_helper.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:window_manager/window_manager.dart';

import '../models/video_audio_item.dart';

class ControlsController extends GetxController {
  static ControlsController get to => Get.find();

  final storage = RpLocalStorage();
  final Player player =
      VideoAndControlController.to.videoPlayerController.player;

  Timer? _seekDebounceTimer;

  RxDouble currentVideoProgress = 0.0.obs;
  RxBool isProgressIndicatorOnDrag = false.obs;

  Rx<Duration?> videoPosition = Rx<Duration?>(null);
  Rx<Duration?> videoDuration = Rx<Duration?>(null);

  bool get _usesNativeBackend =>
      SettingsController.to.settings.playbackBackend != PlaybackBackendKind.mpv;

  Future<void> _seek(Duration position) async {
    if (_usesNativeBackend) {
      await NativePlaybackBackendController.to
          .seek(position.inMilliseconds / 1000);
    } else {
      await player.seek(position);
    }
  }

  Future<void> seekToPosition(Duration position) async {
    final duration = videoDuration.value;
    var target = position.isNegative ? Duration.zero : position;
    if (duration != null && target > duration) {
      target = duration;
    }
    await _seek(target);
  }

  void play() async {
    final currentVideoUrl = VideoAndControlController.to.currentVideoUrl;
    if (currentVideoUrl.isEmpty) {
      await _pickFileAndPlay();
    } else if (_usesNativeBackend) {
      await NativePlaybackBackendController.to.play();
    } else {
      await player.play();
    }
  }

  Future<void> pause() async {
    if (_usesNativeBackend) {
      await NativePlaybackBackendController.to.pause();
    } else {
      await player.pause();
    }
  }

  bool _resumePlaybackAfterMouseSeek = false;
  Future<void>? _mouseSeekStart;

  Future<void> beginMouseSeek() {
    return _mouseSeekStart ??= _beginMouseSeek();
  }

  Future<void> _beginMouseSeek() async {
    if (!SettingsController.to.settings.pauseWhenSeekingWithMouse) return;
    _resumePlaybackAfterMouseSeek =
        VideoAndControlController.to.isVideoPlaying.value;
    if (_resumePlaybackAfterMouseSeek) {
      await pause();
    }
  }

  Future<void> endMouseSeek() async {
    try {
      await _mouseSeekStart;
    } finally {
      final shouldResume = _resumePlaybackAfterMouseSeek;
      _resumePlaybackAfterMouseSeek = false;
      _mouseSeekStart = null;
      if (shouldResume) {
        if (_usesNativeBackend) {
          await NativePlaybackBackendController.to.play();
        } else {
          await player.play();
        }
      }
    }
  }

  Future<void> stop() async {
    if (_usesNativeBackend) {
      await NativePlaybackBackendController.to.stop();
    } else {
      await player.stop();
    }
    resetPlayer();
  }

  void pauseOrPlay() async {
    if (_usesNativeBackend) {
      if (NativePlaybackBackendController.to.isPlaying.value) {
        await NativePlaybackBackendController.to.pause();
      } else {
        await NativePlaybackBackendController.to.play();
      }
    } else {
      await player.playOrPause();
    }
  }

  void open() async {
    await _pickFileAndPlay();
  }

  Future<void> openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme.isEmpty) {
      throw ArgumentError.value(url, 'url', 'Invalid URL');
    }

    final name = uri.pathSegments.isNotEmpty
        ? uri.pathSegments.last
        : uri.host.isNotEmpty
            ? uri.host
            : url;
    final item = VideoOrAudioItem(name, uri.toString());
    await _loadSourceAndAddToPlaylist(item);
  }

  Future<void> openFolder() async {
    final directoryPath = await FilePicker.platform.getDirectoryPath();
    if (directoryPath == null || directoryPath.isEmpty) return;

    await AlbumController.to.setDefaultAlbum(
      directoryPath,
      makeDirectoryPath: false,
    );
    await AlbumContentController.to.loadDirectory(directoryPath);
    final firstMedia = AlbumContentController.to.currentContent
        .firstWhereOrNull((item) => !item.isDirectory);
    if (firstMedia == null) return;

    AlbumController.to.updateAlbumCurrentItemToPlay(firstMedia.location);
    await AlbumController.to.dumpAllAlbumsToStorage();
    await VideoAndControlController.to.loadVideoFromUrl(
      VideoOrAudioItem(firstMedia.name, firstMedia.location),
    );
    WindowActionsController.to.maximizeWindow();
  }

  Future<void> openFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) return;

    final sources = text
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final validSources = sources.where((source) {
      final uri = Uri.tryParse(source);
      return uri?.scheme.isNotEmpty == true ||
          FileSystemEntity.isFileSync(source);
    }).toList();
    if (validSources.isEmpty) return;

    final firstSource = validSources.first;
    final uri = Uri.tryParse(firstSource);
    if (uri?.scheme.isNotEmpty == true) {
      await openUrl(firstSource);
    } else {
      await _openLocalFile(firstSource);
    }

    for (final source in validSources.skip(1)) {
      final sourceUri = Uri.tryParse(source);
      final isUrl = sourceUri?.scheme.isNotEmpty == true;
      final itemName = isUrl
          ? (sourceUri!.pathSegments.isNotEmpty
              ? sourceUri.pathSegments.last
              : sourceUri.host)
          : path.basename(source);
      AlbumContentController.to.addToCurrentPlaylistContent(
        PlaylistItem(
          name: itemName,
          location: source,
          isDirectory: false,
        ),
      );
    }
  }

  Future<void> reopenCurrentItem() async {
    final media = VideoAndControlController.to.currentVideo.value;
    if (media == null) return;
    await VideoAndControlController.to.loadVideoFromUrl(media);
  }

  void goNextItemInPlaylist() {
    AlbumContentController.to.goNextItemInPlaylist();
  }

  void goPreviousItemInPlaylist() {
    AlbumContentController.to.goPreviousItemInPlaylist();
  }

  String getFormattedTimeWatched() {
    if (videoPosition.value == null) return RpText.defaultVideoTimeWatched;
    return RpDurationHelper.formatDuration(videoPosition.value!);
  }

  Duration _calculateSeekTime({required bool isBigSeek}) {
    final seekSettings = SeekSettingsController.to.settings.value;

    if (seekSettings.mode == SeekMode.adaptive) {
      // Percentage-based (adaptive)
      final duration = videoDuration.value;
      if (duration == null) {
        return const Duration(seconds: 10);
      }
      final percentage = isBigSeek
          ? seekSettings.bigSeekPercentage
          : seekSettings.regularSeekPercentage;
      return Duration(seconds: (duration.inSeconds * percentage).round());
    } else {
      // Fixed seconds
      final seconds = isBigSeek
          ? seekSettings.bigSeekSeconds
          : seekSettings.regularSeekSeconds;
      return Duration(seconds: seconds);
    }
  }

  Future<void> seekBackward() async {
    final seekTime = _calculateSeekTime(isBigSeek: false);
    final position = videoPosition.value?.inSeconds ?? 0;
    final seekTo = position - seekTime.inSeconds;
    if (seekTo < 0) return;
    await _seek(Duration(seconds: seekTo));
  }

  Future<void> seekForward() async {
    final seekTime = _calculateSeekTime(isBigSeek: false);
    final position = videoPosition.value?.inSeconds ?? 0;
    final seekTo = position + seekTime.inSeconds;
    await _seek(Duration(seconds: seekTo));
  }

  Future<void> bigSeekBackward() async {
    final seekTime = _calculateSeekTime(isBigSeek: true);
    final position = videoPosition.value?.inSeconds ?? 0;
    final seekTo = position - seekTime.inSeconds;
    if (seekTo < 0) return;
    await _seek(Duration(seconds: seekTo));
  }

  Future<void> bigSeekForward() async {
    final seekTime = _calculateSeekTime(isBigSeek: true);
    final position = videoPosition.value?.inSeconds ?? 0;
    final seekTo = position + seekTime.inSeconds;
    await _seek(Duration(seconds: seekTo));
  }

  String getFormattedTotalDuration() {
    if (videoDuration.value == null) return RpText.defaultVideoDuration;
    return RpDurationHelper.formatDuration(videoDuration.value!);
  }

  void videoOnPanUpdate(RenderBox box, DragUpdateDetails details) {
    if (VideoAndControlController.to.currentVideo.value == null) return;
    double localDx = details.localPosition.dx;
    double totalWidth = box.size.width;
    double newProgress = (localDx / totalWidth).clamp(0.0, 1.0);

    currentVideoProgress.value = newProgress;
    isProgressIndicatorOnDrag.value = true;
  }

  Future<void> videoOnPanEnd() async {
    if (VideoAndControlController.to.currentVideo.value == null) return;
    final progress = currentVideoProgress.value;
    if (videoDuration.value == null) return;
    final duration = videoDuration.value!;
    final seekPosition =
        Duration(seconds: (progress * duration.inSeconds).toInt());

    await _seek(seekPosition);
    isProgressIndicatorOnDrag.value = false;
  }

  Future<void> videoOnTapDown(RenderBox box, TapDownDetails details) async {
    if (VideoAndControlController.to.currentVideo.value == null) return;
    double localDx = details.localPosition.dx;
    double totalWidth = box.size.width;
    double newProgress = (localDx / totalWidth).clamp(0.0, 1.0);

    ControlsController.to.currentVideoProgress.value = newProgress;
    if (ControlsController.to.videoDuration.value != null) {
      final duration = ControlsController.to.videoDuration.value!;
      final seekPosition =
          Duration(seconds: (newProgress * duration.inSeconds).toInt());
      await _seek(seekPosition);
    }
  }

  void updateProgressFromPosition() {
    if (videoPosition.value == null ||
        videoDuration.value == null ||
        videoDuration.value!.inMilliseconds == 0 ||
        isProgressIndicatorOnDrag.value) {
      return;
    }
    double progress = videoPosition.value!.inMilliseconds /
        videoDuration.value!.inMilliseconds;
    progress = progress.clamp(0.0, 1.0);
    currentVideoProgress.value = progress;
  }

  Future<void> updateVideoProgress(double progress,
      {bool delayUiUpdate = false}) async {
    if (videoDuration.value == null) return;

    currentVideoProgress.value = progress;
    final duration = videoDuration.value!;
    final seekPosition =
        Duration(seconds: (progress * duration.inSeconds).toInt());

    if (delayUiUpdate) {
      _seekDebounceTimer?.cancel();
      _seekDebounceTimer = Timer(const Duration(milliseconds: 300), () async {
        await _seek(seekPosition);
      });
    } else {
      _seekDebounceTimer?.cancel();
      await _seek(seekPosition);
    }
  }

  void resetPlayer() {
    if (_usesNativeBackend) {
      unawaited(NativePlaybackBackendController.to.stop());
    }
    videoDuration.value = null;
    videoPosition.value = null;
    currentVideoProgress.value = 0;
    VideoAndControlController.to.currentVideoUrl.value = "";
    VideoAndControlController.to.currentVideo.value = null;
    VolumeController.to.currentVolume.value = 0;
    PlaylistController.to.isPlaylistWindowOpened.value = false;
    windowManager.setSize(RpSizes.initialAppWindowSize);
    _resetDefaultAlbum();
  }

  void resetVideoProgress() {
    currentVideoProgress.value = 0;
    videoPosition.value = null;
    videoDuration.value = null;
  }

  void _resetDefaultAlbum() {
    AlbumController.to.updateSelectedAlbumIndex(0);
    AlbumController.to.updateAlbumCurrentItemToPlay("");
    AlbumController.to.setDefaultAlbum("");
    AlbumContentController.to.currentContent.clear();
  }

  Future<void> _pickFileAndPlay() async {
    FilePickerResult? result = await FilePicker.platform
        .pickFiles(type: FileType.video, allowMultiple: false);

    if (result != null) {
      final file = result.files.single;
      if (file.path == null || file.extension == null) return;
      final filePath = file.path!;

      await _openLocalFile(filePath, name: file.name, size: file.size);
    }
  }

  Future<void> _openLocalFile(
    String filePath, {
    String? name,
    int? size,
  }) async {
    final item = VideoOrAudioItem(
      name ?? path.basename(filePath),
      filePath,
      size: size ?? 0,
    );
    await _loadSourceAndAddToPlaylist(item);
  }

  Future<void> _loadSourceAndAddToPlaylist(VideoOrAudioItem item) async {
    await VideoAndControlController.to.loadVideoFromUrl(item);
    final shouldClear = SettingsController.to.settings.playlistLoadBehavior ==
        PlaylistLoadBehavior.clearAndReplace;
    if (shouldClear) {
      AlbumContentController.to.currentContent.clear();
    }
    AlbumContentController.to.addToCurrentPlaylistContent(
      PlaylistItem(
        name: item.name,
        location: item.location,
        isDirectory: false,
      ),
    );
    AlbumController.to.updateSelectedAlbumIndex(0);
    AlbumController.to.updateAlbumCurrentItemToPlay(item.location);
    await AlbumController.to.dumpAllAlbumsToStorage();

    if (!Uri.parse(item.location).hasScheme) {
      await AlbumController.to.setDefaultAlbum(
        item.location,
        currentItemToPlay: item.location,
      );
      await AlbumContentController.to.loadSimilarContentInDefaultAlbum(
        path.basename(item.location),
        path.dirname(item.location),
      );
      AlbumContentController.to.updatePlaylistItemDuration(item.location);
    }

    WindowActionsController.to.maximizeWindow();
    if (_usesNativeBackend) {
      await NativePlaybackBackendController.to.play();
    } else {
      await player.play();
    }
  }
}
