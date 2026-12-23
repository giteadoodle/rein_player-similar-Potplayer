import 'dart:async';
import 'dart:io';

import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/developer/controller/developer_log_controller.dart';
import 'package:rein_player/features/playback/controller/ab_loop_controller.dart';
import 'package:rein_player/features/playback/controller/bookmark_controller.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/playback_speed_controller.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/features/playback/controller/volume_controller.dart';
import 'package:rein_player/features/playback/models/video_audio_item.dart';
import 'package:rein_player/features/player_frame/controller/window_actions_controller.dart';
import 'package:rein_player/features/playlist/controller/album_content_controller.dart';
import 'package:rein_player/features/playlist/controller/album_controller.dart';
import 'package:rein_player/features/playlist/models/playlist_item.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/device/rp_device_utils.dart';
import 'package:rein_player/utils/helpers/media_helper.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';

import '../../../core/video_player.dart';
import '../../../utils/constants/rp_sizes.dart';
import 'controls_controller.dart';

class VideoAndControlController extends GetxController {
  static VideoAndControlController get to => Get.find();

  final storage = RpLocalStorage();

  final isVideoPlaying = false.obs;
  final isVideoCompleted = false.obs;
  final isFullScreenMode = false.obs;
  Rx<String> currentVideoUrl = "".obs;
  Rx<VideoOrAudioItem?> currentVideo = Rx<VideoOrAudioItem?>(null);

  Rx<double> videoAndControlScreenSize =
      RpSizes.minWindowAndControlScreenSize.obs;

  Player player = VideoPlayer.getInstance.player;
  late final videoPlayerController = VideoController(player);
  RxDouble reloadPlayerView = 0.0.obs;

  Timer? _positionSaveTimer;

  @override
  void dispose() async {
    await _stopPositionSaver();
    super.dispose();
    await videoPlayerController.player.dispose();
    videoPlayerController.player.dispose();
  }

  // Load saved position for a video
  int? _getSavedPosition(String videoPath) {
    try {
      if (!AlbumController.to.shouldRememberPlaybackPositions()) {
        return null;
      }
      final positions =
          storage.readData<Map>(RpKeysConstants.videoPositionsKey);
      if (positions == null) return null;

      final position = positions[videoPath];
      return position != null ? position['position'] as int : null;
    } catch (e) {
      return null;
    }
  }

  // Save current position to storage
  Future<void> _saveCurrentPosition() async {
    try {
      if (!AlbumController.to.shouldRememberPlaybackPositions()) {
        return;
      }
      final video = currentVideo.value;
      final position = ControlsController.to.videoPosition.value;

      if (video == null || position == null) return;
      // Don't save if <5 seconds
      if (position.inSeconds < 5) return;

      final duration = ControlsController.to.videoDuration.value;
      if (duration != null && position.inSeconds > duration.inSeconds - 10) {
        // Don't save if within 10 seconds of end (video completed)
        return;
      }

      final positions =
          storage.readData<Map>(RpKeysConstants.videoPositionsKey) ?? {};
      positions[video.location] = {
        'position': position.inSeconds,
        'lastWatched': DateTime.now().toIso8601String(),
      };

      await storage.saveData(RpKeysConstants.videoPositionsKey, positions);
    } catch (e) {
      // do nothing
    }
  }

  // Start periodic position saving
  void _startPositionSaver() {
    _positionSaveTimer?.cancel();
    _positionSaveTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _saveCurrentPosition(),
    );
  }

  // Stop and save position
  Future<void> _stopPositionSaver() async {
    _positionSaveTimer?.cancel();
    await _saveCurrentPosition();
  }

  /// load media file from url
  Future<void> loadVideoFromUrl(VideoOrAudioItem media,
      {bool play = true}) async {
    // Save position of previous video before switching
    await _saveCurrentPosition();

    // if (currentVideo.value?.location == media.location) return;
    currentVideoUrl.value = media.location;
    currentVideo.value = media;
    ControlsController.to.resetVideoProgress();

    // Load bookmarks for new video
    BookmarkController.to.loadBookmarksForVideo(media.location);

    // Auto-load PBF file if exists
    await ABLoopController.to.autoLoadPBFForVideo(media.location);

    VolumeController.to.currentVolume.value =
        VolumeController.to.currentVolume.value == 0
            ? RpSizes.defaultVolume
            : VolumeController.to.currentVolume.value;

    final windowSize = await RpDeviceUtils.getWindowFrameSize();
    if (windowSize.height == RpSizes.initialAppWindowSize.height &&
        windowSize.width == RpSizes.initialAppWindowSize.width) {
      await RpDeviceUtils.setWindowFrameSize(
          RpSizes.initialVideoLoadedAppWidowSize);
    }

    /// Add media streams to gather info
    addMediaStreamsForInfo();
    final playbackBackend = SettingsController.to.settings.playbackBackend;
    await NativePlaybackBackendController.to.setBackend(playbackBackend);
    await VideoProcessingController.to.applyToActiveBackend();
    if (playbackBackend == PlaybackBackendKind.mpv) {
      await videoPlayerController.player
          .open(Media(media.playbackLocation ?? media.location));
    } else {
      await NativePlaybackBackendController.to
          .open(media.playbackLocation ?? media.location);
    }
    await SubtitleController.to.onMediaOpened(media.location);
    await PlaybackSpeedController.to.applyCurrentSpeed();
    await _recordPlayedMedia(media);
    await VolumeController.to.ensureVolume();

    // Restore saved position (wait a bit for player to be ready)
    final savedPosition = _getSavedPosition(media.location);
    if (savedPosition != null && savedPosition > 5) {
      // Small delay to ensure player is ready
      await Future.delayed(const Duration(milliseconds: 100));
      if (playbackBackend == PlaybackBackendKind.mpv) {
        await videoPlayerController.player
            .seek(Duration(seconds: savedPosition));
      } else {
        await NativePlaybackBackendController.to.seek(savedPosition.toDouble());
      }
    }

    if (play) {
      if (playbackBackend == PlaybackBackendKind.mpv) {
        await videoPlayerController.player.play();
      } else {
        await NativePlaybackBackendController.to.play();
      }
    } else {
      if (playbackBackend == PlaybackBackendKind.mpv) {
        await videoPlayerController.player.pause();
      } else {
        await NativePlaybackBackendController.to.pause();
      }
    }

    // Start saving position periodically
    _startPositionSaver();
  }

  Future<bool> seekChapter(int direction) async {
    if (direction != -1 && direction != 1) {
      throw ArgumentError.value(direction, 'direction', 'Must be -1 or 1.');
    }
    if (SettingsController.to.settings.playbackBackend !=
            PlaybackBackendKind.mpv ||
        currentVideo.value == null) {
      return false;
    }

    final chapterCount = int.tryParse(
          await VideoPlayer.getInstance.getProperty('chapter-list/count'),
        ) ??
        0;
    if (chapterCount == 0) return false;

    await VideoPlayer.getInstance.command([
      'add',
      'chapter',
      direction.toString(),
    ]);
    return true;
  }

  Future<void> _recordPlayedMedia(VideoOrAudioItem media) async {
    final played = storage.readData<List>(RpKeysConstants.playedMediaKey) ?? [];
    final entries = played.whereType<Map>().where(
          (entry) => entry['location'] != media.location,
        );
    final updated = [
      {
        'name': media.name,
        'location': media.location,
        'lastPlayed': DateTime.now().toIso8601String(),
      },
      ...entries,
    ].take(500).toList();
    await storage.saveData(RpKeysConstants.playedMediaKey, updated);
  }

  void addMediaStreamsForInfo() {
    final playbackBackend = SettingsController.to.settings.playbackBackend;
    if (playbackBackend != PlaybackBackendKind.mpv) {
      final nativeController = NativePlaybackBackendController.to;
      nativeController.isPlaying.listen((playing) {
        isVideoPlaying.value = playing;
      });
      nativeController.duration.listen((duration) {
        ControlsController.to.videoDuration.value = duration;
      });
      nativeController.position.listen((position) {
        ControlsController.to.videoPosition.value = position;
        ControlsController.to.updateProgressFromPosition();
      });
      nativeController.completed.listen((completed) async {
        if (completed) {
          await _handlePlaybackCompleted();
        }
      });
      return;
    }

    /// playing listener
    player.stream.playing.listen((playing) {
      isVideoPlaying.value = playing;
    });

    /// duration listener
    player.stream.duration.listen((duration) {
      ControlsController.to.videoDuration.value = duration;
    });

    /// current video position listener
    player.stream.position.listen((position) {
      ControlsController.to.videoPosition.value = position;
      ControlsController.to.updateProgressFromPosition();
    });

    /// current video completion status
    player.stream.completed.listen((isCompleted) async {
      if (isCompleted && !isVideoCompleted.value) {
        await _handlePlaybackCompleted();
      }
    });
  }

  Future<void> _handlePlaybackCompleted() async {
    if (isVideoCompleted.value) return;
    isVideoCompleted.value = true;

    final repeatMode = SettingsController.to.settings.repeatPlaybackMode;
    final video = currentVideo.value;
    if (video != null) {
      final positions =
          storage.readData<Map>(RpKeysConstants.videoPositionsKey) ?? {};
      positions.remove(video.location);
      await storage.saveData(RpKeysConstants.videoPositionsKey, positions);
    }

    if (repeatMode == RepeatPlaybackMode.repeatItem) {
      await _restartCurrentPlayback();
      isVideoCompleted.value = false;
      return;
    }

    final currentVideoIndex =
        AlbumContentController.to.getIndexOfCurrentItemInPlaylist();
    final hasNextItem = currentVideoIndex != -1 &&
        currentVideoIndex + 1 < AlbumContentController.to.currentContent.length;

    if (hasNextItem) {
      await AlbumContentController.to.goNextItemInPlaylist();
    } else if (repeatMode == RepeatPlaybackMode.repeatPlaylist &&
        AlbumContentController.to.currentContent.isNotEmpty) {
      final firstMedia = AlbumContentController.to.currentContent
          .firstWhereOrNull((item) => !item.isDirectory);
      if (firstMedia != null) {
        await AlbumContentController.to.playItem(firstMedia);
      }
    } else {
      final behavior = SettingsController.to.settings.playlistEndBehavior;
      if (behavior == PlaylistEndBehavior.showHomeScreen) {
        currentVideoUrl.value = '';
        currentVideo.value = null;
      } else if (behavior == PlaylistEndBehavior.shutdown) {
        WindowActionsController.to.closeWindow();
      }
    }

    isVideoCompleted.value = false;
  }

  Future<void> _restartCurrentPlayback() async {
    if (SettingsController.to.settings.playbackBackend ==
        PlaybackBackendKind.mpv) {
      await videoPlayerController.player.seek(Duration.zero);
      await videoPlayerController.player.play();
    } else {
      await NativePlaybackBackendController.to.seek(0);
      await NativePlaybackBackendController.to.play();
    }
  }

  Future<void> handleCommandLineArgs(List<String> args) async {
    if (args.isEmpty) return;

    String filePath = args.first.trim();
    ControlsController.to.resetPlayer();

    if (filePath.isNotEmpty) {
      try {
        final media = VideoOrAudioItem(
          filePath.split('/').last,
          filePath,
        );

        await AlbumController.to.setDefaultAlbum(
          filePath,
          currentItemToPlay: filePath,
        );
        await AlbumController.to.dumpAllAlbumsToStorage();

        final playlistItem = PlaylistItem(
          name: filePath.split('/').last,
          location: filePath,
          isDirectory: await FileSystemEntity.isDirectory(filePath),
          type: RpMediaHelper.getPlaylistItemType(filePath),
        );

        final shouldClear =
            SettingsController.to.settings.playlistLoadBehavior ==
                PlaylistLoadBehavior.clearAndReplace;
        AlbumContentController.to.addItemsToPlaylistContent([playlistItem],
            clearBefore: shouldClear);

        await loadVideoFromUrl(media);
        WindowActionsController.to.maximizeWindow();
      } catch (e) {
        DeveloperLogController.to.log("Error handling file: $e");
      }
    }
  }
}
