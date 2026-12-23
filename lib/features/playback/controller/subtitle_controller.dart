import 'dart:developer';
import 'dart:io';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/subtitles/subtitle_translation_dialog.dart';
import 'package:rein_player/features/subtitles/subtitle_search_dialog.dart';
import 'package:rein_player/features/subtitles/whisper_subtitle_dialog.dart';
import 'package:rein_player/features/subtitles/subtitle_browser_dialog.dart';
import 'package:rein_player/features/subtitles/subtitle_language_sync_dialog.dart';
import 'package:rein_player/features/subtitles/subtitle_fade_3d_dialog.dart';
import 'package:rein_player/features/subtitles/subtitle_processing_dialog.dart';
import 'package:rein_player/features/subtitles/subtitle_url_download_dialog.dart';
import 'package:rein_player/features/subtitles/real_time_whisper_dialog.dart';
import 'package:rein_player/features/subtitles/subtitle_provider_api_dialog.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:rein_player/utils/localization/tr_args.dart';

import '../../settings/models/settings.dart';

class SubtitleController extends GetxController {
  static SubtitleController get to => Get.find();

  final storage = RpLocalStorage();

  final player = VideoAndControlController.to.videoPlayerController.player;

  RxBool isSubtitleEnabled = false.obs;
  String currentSubtitleContent = "";

  Future<void> setSubtitleProperty(String name, String value) async {
    final backend = SettingsController.to.settings.playbackBackend;
    if (backend == PlaybackBackendKind.mpv) {
      if (player.platform is NativePlayer) {
        await (player.platform as dynamic).setProperty(name, value);
      }
    } else {
      await NativePlaybackBackendController.to.setProperty(name, value);
    }
  }

  Future<void> applySubtitleContent(String content) async {
    final backend = SettingsController.to.settings.playbackBackend;
    if (backend == PlaybackBackendKind.mpv) {
      await player.setSubtitleTrack(SubtitleTrack.data(content));
    } else {
      await NativePlaybackBackendController.to.setProperty(
        'subtitle-content',
        content,
      );
    }
  }

  @override
  void onInit() async {
    super.onInit();
    final settingsData = await storage.readData(RpKeysConstants.settingsKey);
    if (settingsData != null) {
      final settings = Settings.fromJson((settingsData));
      isSubtitleEnabled.value = settings.isSubtitleEnabled;
    }
  }

  /// load subtitle from file system
  void loadSubtitle() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['srt', 'vtt', 'ass', 'ssa'],
      allowMultiple: false,
    );

    if (result != null) {
      String filePath = result.files.single.path!;
      final file = File(filePath);
      final content = await file.readAsString();
      log(content);

      final extension = filePath.split(".").last.toLowerCase();
      if (extension == "srt" ||
          extension == "vtt" ||
          extension == "ass" ||
          extension == "ssa") {
        currentSubtitleContent = content;
        isSubtitleEnabled.value = true;
        await applySubtitleContent(content);
        RpSnackbar.success(
          title: LocaleKeys.snackSubtitleLoaded.tr,
          message: LocaleKeys.snackSubtitleLoadedMsg.tr,
        );
      } else {
        RpSnackbar.error(
          message: LocaleKeys.snackSubtitleFormatError.tr,
        );
      }
    }
  }

  Future<void> disableSubtitle() async {
    final backend = SettingsController.to.settings.playbackBackend;
    if (backend == PlaybackBackendKind.mpv) {
      await player.setSubtitleTrack(SubtitleTrack.no());
    } else {
      await NativePlaybackBackendController.to.setProperty(
        'subtitle-content',
        '',
      );
    }
  }

  static Future<bool> copySubtitleText(String text) async {
    if (text.trim().isEmpty) {
      return false;
    }
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  }

  Future<void> copyCurrentSubtitleToClipboard() async {
    final copied = await copySubtitleText(currentSubtitleContent);
    if (!copied) {
      RpSnackbar.error(
        message: LocaleKeys.snackNoSubtitleAvailable.tr,
      );
      return;
    }
    RpSnackbar.success(
      title: LocaleKeys.copied.tr,
      message: LocaleKeys.copiedToClipboard.trArgsFmt(['subtitle']),
    );
  }

  Future<void> translateCurrentSubtitle() async {
    if (currentSubtitleContent.trim().isEmpty) {
      RpSnackbar.error(
        message: LocaleKeys.snackNoSubtitleAvailable.tr,
      );
      return;
    }

    Get.dialog(
      SubtitleTranslationDialog(
        sourceText: currentSubtitleContent,
        onTranslated: (translatedText) async {
          currentSubtitleContent = translatedText;
          isSubtitleEnabled.value = true;
          await applySubtitleContent(translatedText);
          RpSnackbar.success(
            title: LocaleKeys.copied.tr,
            message: 'Subtitle translation applied',
          );
        },
      ),
    );
  }

  Future<void> createSubtitlesFromAudioWithWhisper() async {
    final mediaLocation = VideoAndControlController.to.currentVideoUrl.value;
    if (mediaLocation.trim().isEmpty) {
      RpSnackbar.error(
        message: LocaleKeys.noVideoPlaying.tr,
      );
      return;
    }

    Get.dialog(
      WhisperSubtitleDialog(
        mediaLocation: mediaLocation,
        onGenerated: (subtitle) async {
          currentSubtitleContent = subtitle;
          isSubtitleEnabled.value = true;
          await applySubtitleContent(subtitle);
          RpSnackbar.success(
            title: 'Whisper',
            message: 'Subtitle generated successfully',
          );
        },
      ),
    );
  }

  Future<void> searchSubtitleProviders() async {
    final mediaLocation = VideoAndControlController.to.currentVideoUrl.value;
    var title = mediaLocation;
    final slash = title.lastIndexOf('/');
    final backslash = title.lastIndexOf('\\');
    final separator = slash > backslash ? slash : backslash;
    if (separator >= 0) {
      title = title.substring(separator + 1);
    }
    final dot = title.lastIndexOf('.');
    if (dot > 0) {
      title = title.substring(0, dot);
    }

    Get.dialog(
      SubtitleSearchDialog(initialTitle: title),
    );
  }

  Future<void> openSubtitleBrowser() async {
    if (currentSubtitleContent.trim().isEmpty) {
      RpSnackbar.error(
        message: LocaleKeys.snackNoSubtitleAvailable.tr,
      );
      return;
    }

    Get.dialog(
      SubtitleBrowserDialog(
        subtitleContent: currentSubtitleContent,
        onApplied: (content) async {
          currentSubtitleContent = content;
          isSubtitleEnabled.value = true;
          await setSubtitleProperty('sub-delay', '0');
          await applySubtitleContent(content);
          RpSnackbar.success(
            title: 'Subtitle Browser',
            message: 'Subtitle sync applied',
          );
          Get.back();
        },
        onOffsetChanged: (seconds) async {
          await setSubtitleProperty(
            'sub-delay',
            seconds.toString(),
          );
        },
      ),
    );
  }

  Future<void> openLanguageAndSyncSettings() async {
    Get.dialog(
      SubtitleLanguageSyncDialog(
        onApply: ({
          required String preferredLanguages,
          required String secondLanguages,
          required SubtitlePriority priority,
          required bool secondTrackEnabled,
          required double secondTrackPosition,
          required double syncOffset,
        }) async {
          await setSubtitleProperty(
            'slang',
            preferredLanguages
                .split(',')
                .map((language) => language.trim())
                .where((language) => language.isNotEmpty)
                .join(','),
          );
          await setSubtitleProperty(
            'sub-delay',
            syncOffset.toString(),
          );
          await setSubtitleProperty(
            'secondary-sid',
            secondTrackEnabled ? 'auto' : 'no',
          );
          await setSubtitleProperty(
            'sub-pos',
            (100 - secondTrackPosition.clamp(0, 100)).toString(),
          );
          Get.back();
        },
      ),
    );
  }

  Future<void> openFadeAnd3DSettings() async {
    Get.dialog(
      SubtitleFade3DDialog(
        onApply: ({
          required bool fadeEnabled,
          required double fadeInPercent,
          required double fadeOutPercent,
          required Subtitle3DMode mode,
        }) async {
          await setSubtitleProperty(
            'sub-fadein',
            fadeEnabled ? (fadeInPercent / 100).toString() : '0',
          );
          await setSubtitleProperty(
            'sub-fadeout',
            fadeEnabled ? (fadeOutPercent / 100).toString() : '0',
          );
          switch (mode) {
            case Subtitle3DMode.sbs:
              await setSubtitleProperty(
                'vf',
                'lavfi=[stereo3d=sbsl:ml]',
              );
              break;
            case Subtitle3DMode.tab:
              await setSubtitleProperty(
                'vf',
                'lavfi=[stereo3d=tbl:ml]',
              );
              break;
            case Subtitle3DMode.disabled:
              await setSubtitleProperty('vf', '');
              break;
          }
          Get.back();
        },
      ),
    );
  }

  Future<void> openProcessingSettings() async {
    Get.dialog(
      SubtitleProcessingDialog(
        onApply: ({
          required bool forceLibass,
          required bool overrideStyle,
          required bool ignoreHtml,
          required bool forceMargins,
        }) async {
          await setSubtitleProperty(
            'sub-ass-use-video-data',
            forceLibass ? 'yes' : 'no',
          );
          await setSubtitleProperty(
            'sub-ass-override',
            overrideStyle ? 'yes' : 'no',
          );
          await setSubtitleProperty(
            'sub-ass-force-margins',
            forceMargins ? 'yes' : 'no',
          );
          Get.back();
        },
      ),
    );
  }

  Future<void> saveCurrentSubtitleNextToVideo() async {
    if (currentSubtitleContent.trim().isEmpty) {
      RpSnackbar.error(
        message: LocaleKeys.snackNoSubtitleAvailable.tr,
      );
      return;
    }

    final mediaLocation = VideoAndControlController.to.currentVideoUrl.value;
    if (mediaLocation.trim().isEmpty) {
      RpSnackbar.error(
        message: LocaleKeys.noVideoPlaying.tr,
      );
      return;
    }

    final slash = mediaLocation.lastIndexOf('/');
    final backslash = mediaLocation.lastIndexOf('\\');
    final separator = slash > backslash ? slash : backslash;
    if (separator < 0) return;

    var filename = mediaLocation.substring(separator + 1);
    final dot = filename.lastIndexOf('.');
    if (dot > 0) {
      filename = filename.substring(0, dot);
    }
    final outputPath =
        '${mediaLocation.substring(0, separator + 1)}$filename.srt';
    final outputFile = File(outputPath);

    Future<void> save() async {
      await outputFile.writeAsString(
        currentSubtitleContent,
        flush: true,
      );
      final metadataFile = File('${outputFile.path}.json');
      final savedOffset =
          storage.readData<double>(RpKeysConstants.subtitleSyncOffsetKey);
      await metadataFile.writeAsString(
        jsonEncode({
          'title': filename,
          'format': 'SRT',
          'language': storage.readData<String>(
                RpKeysConstants.subtitlePreferredLanguagesKey,
              ) ??
              '',
          'source': 'ReinPlayer',
          'video': mediaLocation,
          'syncOffsetSeconds': savedOffset ?? 0,
          'savedAt': DateTime.now().toIso8601String(),
        }),
        flush: true,
      );
      RpSnackbar.success(
        title: 'Subtitle Saved',
        message: outputPath,
      );
    }

    if (await outputFile.exists()) {
      Get.defaultDialog(
        title: 'Overwrite subtitle?',
        middleText: outputPath,
        textConfirm: 'Overwrite',
        textCancel: 'Cancel',
        onConfirm: () async {
          await save();
          Get.back();
        },
      );
    } else {
      await save();
    }
  }

  Future<void> downloadSubtitleFromUrl() async {
    Get.dialog(
      SubtitleUrlDownloadDialog(
        onDownloaded: (content) async {
          currentSubtitleContent = content;
          isSubtitleEnabled.value = true;
          await applySubtitleContent(content);
          RpSnackbar.success(
            title: 'Subtitle Downloaded',
            message: 'Subtitle loaded successfully',
          );
        },
      ),
    );
  }

  Future<void> openSubtitleUploadWebsite() async {
    await launchUrl(
      Uri.parse('https://www.opensubtitles.com/en/upload'),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> openRealTimeWhisper() async {
    final mediaLocation = VideoAndControlController.to.currentVideoUrl.value;
    if (mediaLocation.trim().isEmpty) {
      RpSnackbar.error(
        message: LocaleKeys.noVideoPlaying.tr,
      );
      return;
    }
    Get.dialog(
      RealTimeWhisperDialog(
        mediaLocation: mediaLocation,
        onGenerated: (subtitle) async {
          currentSubtitleContent = subtitle;
          isSubtitleEnabled.value = true;
          await applySubtitleContent(subtitle);
          RpSnackbar.success(
            title: 'Real-time Whisper',
            message: 'Subtitle chunks generated successfully',
          );
        },
      ),
    );
  }

  Future<void> openProviderApiDialog() async {
    final mediaLocation = VideoAndControlController.to.currentVideoUrl.value;
    var title = mediaLocation;
    final slash = title.lastIndexOf('/');
    final backslash = title.lastIndexOf('\\');
    final separator = slash > backslash ? slash : backslash;
    if (separator >= 0) {
      title = title.substring(separator + 1);
    }
    final dot = title.lastIndexOf('.');
    if (dot > 0) {
      title = title.substring(0, dot);
    }

    Get.dialog(
      SubtitleProviderApiDialog(
        title: title,
        mediaLocation: mediaLocation,
        onDownloaded: (content) async {
          currentSubtitleContent = content;
          isSubtitleEnabled.value = true;
          await applySubtitleContent(content);
          RpSnackbar.success(
            title: 'Subtitle Downloaded',
            message: 'OpenSubtitles subtitle loaded',
          );
        },
      ),
    );
  }

  /// toggle subtitle
  void toggleSubtitle() async {
    if (isSubtitleEnabled.value) {
      isSubtitleEnabled.value = false;
      await disableSubtitle();
    } else {
      isSubtitleEnabled.value = true;
      if (currentSubtitleContent.isNotEmpty) {
        await applySubtitleContent(currentSubtitleContent);
      } else {
        final backend = SettingsController.to.settings.playbackBackend;
        if (backend == PlaybackBackendKind.mpv) {
          await player.setSubtitleTrack(SubtitleTrack.auto());
        }
      }
    }
    final settings = SettingsController.to.settings;
    settings.isSubtitleEnabled = isSubtitleEnabled.value;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
  }
}
