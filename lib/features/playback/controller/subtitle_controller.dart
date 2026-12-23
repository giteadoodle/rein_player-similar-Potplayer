import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path/path.dart' as p;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/core/open_subtitles_service.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/features/playback/controller/video_and_controls_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/features/settings/controller/subtitle_styling_controller.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class SubtitleController extends GetxController {
  static SubtitleController get to => Get.find();

  static const _subtitleExtensions = ['srt', 'vtt', 'ass', 'ssa'];

  final storage = RpLocalStorage();
  final player = VideoAndControlController.to.videoPlayerController.player;
  final openSubtitles = OpenSubtitlesService.instance;

  final RxBool isSubtitleEnabled = false.obs;
  String currentSubtitleContent = '';
  String? translatedSubtitleContent;
  String currentSubtitlePath = '';
  String currentMediaLocation = '';

  bool get isSupported =>
      SettingsController.to.settings.playbackBackend == PlaybackBackendKind.mpv;

  bool get canSaveCurrentSubtitle =>
      currentSubtitleContent.isNotEmpty && currentSubtitlePath.isNotEmpty;

  String? get localMediaPath => _tryLocalMediaPath(currentMediaLocation);

  String get displayedSubtitleContent =>
      translatedSubtitleContent ?? currentSubtitleContent;

  @override
  void onInit() {
    super.onInit();
    isSubtitleEnabled.value = SettingsController.to.settings.isSubtitleEnabled;
  }

  Future<void> onMediaOpened(String mediaLocation) async {
    currentMediaLocation = mediaLocation;
    currentSubtitleContent = '';
    translatedSubtitleContent = null;
    currentSubtitlePath = '';
    if (!isSupported) return;
    if (_tryLocalMediaPath(mediaLocation) == null) {
      await _applySelectedTrack();
      await applySubtitleDelay();
      return;
    }

    final savedPath = _savedSubtitlePath(mediaLocation);
    if (savedPath != null) {
      final file = File(savedPath);
      if (!await file.exists()) {
        RpSnackbar.error(message: LocaleKeys.subtitleMissingFile.tr);
        await _removeSavedSubtitleSelection(mediaLocation);
        await _applySelectedTrack();
        await applySubtitleDelay();
        return;
      }
      await _loadSubtitleFile(
        savedPath,
        showSuccess: false,
        enableSubtitle: false,
      );
    }
    await _applySelectedTrack();
    await applySubtitleDelay();
  }

  Future<void> loadSubtitle() async {
    if (!_ensureSupported()) return;
    if (currentMediaLocation.isEmpty) {
      RpSnackbar.error(message: LocaleKeys.noVideoPlaying.tr);
      return;
    }

    FilePickerResult? result;
    try {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: _subtitleExtensions,
        allowMultiple: false,
      );
    } catch (error, stackTrace) {
      debugPrint('Could not open subtitle picker: $error');
      debugPrintStack(stackTrace: stackTrace);
      RpSnackbar.error(message: error.toString());
      return;
    }
    if (result == null) return;
    if (result.files.isEmpty) {
      RpSnackbar.error(message: LocaleKeys.subtitleFilePathUnavailable.tr);
      return;
    }
    final filePath = result.files.single.path;
    if (filePath == null) {
      RpSnackbar.error(message: LocaleKeys.subtitleFilePathUnavailable.tr);
      return;
    }
    await _loadSubtitleFile(filePath, showSuccess: true);
  }

  Future<bool> downloadOnlineSubtitle(OpenSubtitleResult result) async {
    if (!_ensureSupported()) return false;
    if (currentMediaLocation.isEmpty) {
      RpSnackbar.error(message: LocaleKeys.noVideoPlaying.tr);
      return false;
    }
    try {
      final downloaded = await openSubtitles.download(result);
      await loadDownloadedSubtitle(downloaded);
      return true;
    } catch (error, stackTrace) {
      debugPrint('Could not download OpenSubtitles subtitle: $error');
      debugPrintStack(stackTrace: stackTrace);
      RpSnackbar.error(message: error.toString());
      return false;
    }
  }

  Future<void> loadDownloadedSubtitle(DownloadedSubtitle subtitle) async {
    await loadSubtitleContent(subtitle.fileName, subtitle.content);
  }

  Future<void> loadSubtitleContent(String fileName, String content) async {
    if (!_ensureSupported()) {
      throw StateError(LocaleKeys.subtitleBackendUnavailable.tr);
    }
    final extension = p.extension(fileName).replaceFirst('.', '').toLowerCase();
    if (!_subtitleExtensions.contains(extension)) {
      throw const FormatException(
        'The subtitle has an unsupported file format.',
      );
    }
    final home = Platform.environment['HOME'];
    final baseDirectory = Platform.environment['XDG_DATA_HOME'] ??
        (home == null ? null : p.join(home, '.local', 'share'));
    if (baseDirectory == null || baseDirectory.isEmpty) {
      throw StateError('Could not determine the user data directory.');
    }
    final directory =
        Directory(p.join(baseDirectory, 'reinplayer', 'subtitles'));
    await directory.create(recursive: true);
    final name = p
        .basenameWithoutExtension(fileName)
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final output = File(
      p.join(
        directory.path,
        '${name.isEmpty ? 'subtitle' : name}-'
        '${DateTime.now().microsecondsSinceEpoch}.$extension',
      ),
    );
    await output.writeAsString(content);
    await _loadSubtitleFile(output.path, showSuccess: true);
  }

  Future<void> applyTranslatedSubtitle(String content) async {
    if (!_ensureSupported()) return;
    translatedSubtitleContent = content;
    isSubtitleEnabled.value = true;
    await _applySelectedTrack(forceEnabled: true);
    await _persistSubtitleEnabled();
  }

  Future<void> restoreOriginalSubtitle() async {
    translatedSubtitleContent = null;
    await _applySelectedTrack();
  }

  Future<void> _loadSubtitleFile(
    String filePath, {
    required bool showSuccess,
    bool enableSubtitle = true,
  }) async {
    final extension = p.extension(filePath).replaceFirst('.', '').toLowerCase();
    if (!_subtitleExtensions.contains(extension)) {
      RpSnackbar.error(message: LocaleKeys.snackSubtitleFormatError.tr);
      return;
    }

    try {
      final content = await File(filePath).readAsString();
      currentSubtitleContent = content;
      translatedSubtitleContent = null;
      currentSubtitlePath = filePath;
      if (enableSubtitle) isSubtitleEnabled.value = true;
      await _applySelectedTrack(forceEnabled: enableSubtitle);
      await _saveSubtitleSelection();
      if (enableSubtitle) await _persistSubtitleEnabled();
      if (showSuccess) {
        RpSnackbar.success(
          title: LocaleKeys.snackSubtitleLoaded.tr,
          message: LocaleKeys.snackSubtitleLoadedMsg.tr,
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Could not load subtitle file "$filePath": $error');
      debugPrintStack(stackTrace: stackTrace);
      RpSnackbar.error(message: error.toString());
    }
  }

  Future<void> disableSubtitle() => _setSubtitleEnabled(false);

  Future<void> toggleSubtitle() =>
      _setSubtitleEnabled(!isSubtitleEnabled.value);

  Future<void> _setSubtitleEnabled(bool enabled) async {
    if (!_ensureSupported()) return;
    try {
      if (currentMediaLocation.isNotEmpty) {
        if (enabled) {
          await _applySelectedTrack(forceEnabled: true);
        } else {
          await player.setSubtitleTrack(SubtitleTrack.no());
        }
      }
      isSubtitleEnabled.value = enabled;
      await _persistSubtitleEnabled();
    } catch (error, stackTrace) {
      debugPrint('Could not change subtitle visibility: $error');
      debugPrintStack(stackTrace: stackTrace);
      RpSnackbar.error(message: error.toString());
    }
  }

  Future<void> adjustSubtitleDelay(double seconds) async {
    if (!_ensureSupported()) return;
    final styling = SubtitleStylingController.to;
    await styling.updateDelaySeconds(
      styling.settings.value.delaySeconds + seconds,
    );
    await applySubtitleDelay();
  }

  Future<void> resetSubtitleDelay() async {
    if (!_ensureSupported()) return;
    await SubtitleStylingController.to.updateDelaySeconds(0);
    await applySubtitleDelay();
  }

  Future<void> applySubtitleDelay() async {
    if (!isSupported || currentMediaLocation.isEmpty) return;
    final delay = SubtitleStylingController.to.settings.value.delaySeconds;
    try {
      await VideoPlayer.getInstance.setProperty(
        'sub-delay',
        delay.toStringAsFixed(3),
      );
    } catch (error, stackTrace) {
      debugPrint('Could not apply subtitle delay: $error');
      debugPrintStack(stackTrace: stackTrace);
      RpSnackbar.error(message: error.toString());
    }
  }

  Future<void> saveSubtitleAs() async {
    if (!_ensureSaveable()) return;
    final currentPath = currentSubtitlePath;
    final mediaPath = _tryLocalMediaPath(currentMediaLocation);
    final initialPath = currentPath.isNotEmpty
        ? currentPath
        : mediaPath == null
            ? ''
            : p.setExtension(mediaPath, _currentSubtitleExtension);
    final selectedPath = await _chooseSavePath(
      dialogTitle: LocaleKeys.menuSaveSubtitleAs.tr,
      fileName: initialPath.isEmpty ? null : p.basename(initialPath),
      initialDirectory: initialPath.isEmpty ? null : p.dirname(initialPath),
    );
    if (selectedPath == null) return;
    await _writeSubtitle(selectedPath);
  }

  Future<void> saveSubtitleAsVideoFilename() async {
    if (!_ensureSaveable()) return;
    final mediaPath = _tryLocalMediaPath(currentMediaLocation);
    if (mediaPath == null) {
      RpSnackbar.error(message: LocaleKeys.subtitleLocalVideoRequired.tr);
      return;
    }
    final filename = p.setExtension(
      p.basenameWithoutExtension(mediaPath),
      _currentSubtitleExtension,
    );
    final selectedPath = await _chooseSavePath(
      dialogTitle: LocaleKeys.menuSaveSubtitleAsVideo.tr,
      fileName: filename,
      initialDirectory: p.dirname(mediaPath),
    );
    if (selectedPath == null) return;
    await _writeSubtitle(selectedPath);
  }

  Future<void> _writeSubtitle(String selectedPath) async {
    final outputPath = p.setExtension(selectedPath, _currentSubtitleExtension);
    try {
      await File(outputPath).writeAsString(displayedSubtitleContent);
      currentSubtitlePath = outputPath;
      await _saveSubtitleSelection();
      RpSnackbar.success(
        title: LocaleKeys.subtitleSaved.tr,
        message: LocaleKeys.subtitleSavedMsg.tr,
      );
    } catch (error, stackTrace) {
      debugPrint('Could not save subtitle file "$outputPath": $error');
      debugPrintStack(stackTrace: stackTrace);
      RpSnackbar.error(message: error.toString());
    }
  }

  Future<String?> _chooseSavePath({
    required String dialogTitle,
    required String? fileName,
    required String? initialDirectory,
  }) async {
    try {
      return await FilePicker.platform.saveFile(
        dialogTitle: dialogTitle,
        fileName: fileName,
        initialDirectory: initialDirectory,
        type: FileType.custom,
        allowedExtensions: _subtitleExtensions,
      );
    } catch (error, stackTrace) {
      debugPrint('Could not open subtitle save dialog: $error');
      debugPrintStack(stackTrace: stackTrace);
      RpSnackbar.error(message: error.toString());
      return null;
    }
  }

  Future<void> _applySelectedTrack({bool forceEnabled = false}) async {
    final enabled = forceEnabled || isSubtitleEnabled.value;
    if (!enabled) {
      await player.setSubtitleTrack(SubtitleTrack.no());
    } else if (currentSubtitleContent.isNotEmpty) {
      await player.setSubtitleTrack(
        SubtitleTrack.data(displayedSubtitleContent),
      );
    } else {
      await player.setSubtitleTrack(SubtitleTrack.auto());
    }
  }

  String? _savedSubtitlePath(String mediaLocation) {
    final selections =
        storage.readData<Map>(RpKeysConstants.subtitleSelectionsKey);
    final path = selections?[mediaLocation];
    return path is String && path.isNotEmpty ? path : null;
  }

  Future<void> _saveSubtitleSelection() async {
    if (currentMediaLocation.isEmpty ||
        _tryLocalMediaPath(currentMediaLocation) == null ||
        currentSubtitlePath.isEmpty) {
      return;
    }
    final saved = storage.readData<Map>(RpKeysConstants.subtitleSelectionsKey);
    final selections = <String, String>{};
    saved?.forEach((key, value) {
      if (key is String && value is String) selections[key] = value;
    });
    selections[currentMediaLocation] = currentSubtitlePath;
    await storage.saveData(RpKeysConstants.subtitleSelectionsKey, selections);
  }

  Future<void> _removeSavedSubtitleSelection(String mediaLocation) async {
    final saved = storage.readData<Map>(RpKeysConstants.subtitleSelectionsKey);
    if (saved == null || !saved.containsKey(mediaLocation)) return;
    final selections = <String, String>{};
    saved.forEach((key, value) {
      if (key is String && value is String && key != mediaLocation) {
        selections[key] = value;
      }
    });
    await storage.saveData(RpKeysConstants.subtitleSelectionsKey, selections);
  }

  Future<void> _persistSubtitleEnabled() async {
    final settings = SettingsController.to.settings;
    settings.isSubtitleEnabled = isSubtitleEnabled.value;
    await storage.saveData(RpKeysConstants.settingsKey, settings.toJson());
  }

  String get _currentSubtitleExtension {
    final extension =
        p.extension(currentSubtitlePath).replaceFirst('.', '').toLowerCase();
    return _subtitleExtensions.contains(extension) ? extension : 'srt';
  }

  String? _tryLocalMediaPath(String location) {
    final uri = Uri.tryParse(location);
    if (uri == null || !uri.hasScheme) return location;
    if (uri.scheme == 'file') return uri.toFilePath();
    return null;
  }

  bool _ensureSupported() {
    if (isSupported) return true;
    RpSnackbar.info(message: LocaleKeys.subtitleBackendUnavailable.tr);
    return false;
  }

  bool _ensureSaveable() {
    if (!_ensureSupported()) return false;
    if (currentSubtitleContent.isNotEmpty) return true;
    RpSnackbar.error(message: LocaleKeys.subtitleNoFileToSave.tr);
    return false;
  }
}
