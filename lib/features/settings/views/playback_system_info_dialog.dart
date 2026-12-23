import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class PlaybackSystemInfoDialog extends StatelessWidget {
  const PlaybackSystemInfoDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaController = VideoAndControlController.to;
    final nativeController = NativePlaybackBackendController.to;
    return Dialog(
      backgroundColor: RpColors.gray_900,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final packageInfo = snapshot.data;
              return Obx(() {
                final backend = SettingsController.to.settings.playbackBackend;
                final currentVideo = mediaController.currentVideo.value;
                final position = backend == PlaybackBackendKind.mpv
                    ? ControlsController.to.videoPosition.value
                    : nativeController.position.value;
                final duration = backend == PlaybackBackendKind.mpv
                    ? ControlsController.to.videoDuration.value
                    : nativeController.duration.value;
                final isPlaying = backend == PlaybackBackendKind.mpv
                    ? mediaController.isVideoPlaying.value
                    : nativeController.isPlaying.value;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Playback / System Information',
                            style: TextStyle(
                              color: RpColors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: Get.back,
                          icon: const Icon(Icons.close, color: RpColors.white),
                        ),
                      ],
                    ),
                    const Divider(color: RpColors.black_600),
                    _InfoRow(
                      label: 'Playback backend',
                      value: _backendName(backend),
                    ),
                    _InfoRow(
                      label: 'Status',
                      value: currentVideo == null
                          ? 'No media loaded'
                          : isPlaying
                              ? 'Playing'
                              : 'Paused',
                    ),
                    _InfoRow(
                      label: 'Media',
                      value: currentVideo?.location ?? '—',
                    ),
                    _InfoRow(
                      label: 'Position / Duration',
                      value:
                          '${_formatDuration(position)} / ${_formatDuration(duration)}',
                    ),
                    const Divider(color: RpColors.black_600),
                    _InfoRow(
                      label: 'Operating system',
                      value: '${Platform.operatingSystem} '
                          '${Platform.operatingSystemVersion}',
                    ),
                    _InfoRow(
                      label: 'Application',
                      value: packageInfo == null
                          ? snapshot.hasError
                              ? 'Unavailable'
                              : 'Loading…'
                          : '${packageInfo.appName} ${packageInfo.version} '
                              '(${packageInfo.buildNumber})',
                    ),
                    _InfoRow(
                      label: 'Dart',
                      value: Platform.version.split(' ').first,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: Get.back,
                        child: Text(
                          LocaleKeys.close.tr,
                          style: const TextStyle(color: RpColors.accent),
                        ),
                      ),
                    ),
                  ],
                );
              });
            },
          ),
        ),
      ),
    );
  }

  static String _backendName(PlaybackBackendKind backend) => switch (backend) {
        PlaybackBackendKind.mpv => 'mpv',
        PlaybackBackendKind.gstreamer => 'GStreamer',
        PlaybackBackendKind.vlc => 'VLC',
      };

  static String _formatDuration(Duration? duration) {
    if (duration == null) return '—';
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return hours > 0
        ? '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}'
        : '${twoDigits(minutes)}:${twoDigits(seconds)}';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child:
                Text(label, style: const TextStyle(color: RpColors.white_300)),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(color: RpColors.white),
            ),
          ),
        ],
      ),
    );
  }
}
