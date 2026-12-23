import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/argos_translation_service.dart';
import 'package:rein_player/core/subtitle_document_translator.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class SubtitleTranslationDialog extends StatefulWidget {
  const SubtitleTranslationDialog({super.key});

  @override
  State<SubtitleTranslationDialog> createState() =>
      _SubtitleTranslationDialogState();
}

class _SubtitleTranslationDialogState extends State<SubtitleTranslationDialog> {
  static const _languages = <String, String>{
    'ar': 'Arabic',
    'zh': 'Chinese',
    'en': 'English',
    'fr': 'French',
    'de': 'German',
    'id': 'Indonesian',
    'ja': 'Japanese',
    'ko': 'Korean',
    'pt': 'Portuguese',
    'ru': 'Russian',
    'es': 'Spanish',
    'tr': 'Turkish',
    'uk': 'Ukrainian',
    'vi': 'Vietnamese',
  };

  static final _translationService = ArgosTranslationService();
  final _storage = RpLocalStorage();
  String _source = 'en';
  String _target = 'id';
  SubtitleTranslationDisplay _display =
      SubtitleTranslationDisplay.translationOnly;
  bool _working = false;
  String? _message;
  String? _error;

  @override
  void initState() {
    super.initState();
    final saved =
        _storage.readData<Map>(RpKeysConstants.subtitleTranslationSettingsKey);
    if (saved == null) return;
    if (_languages.containsKey(saved['source'])) {
      _source = saved['source'] as String;
    }
    if (_languages.containsKey(saved['target'])) {
      _target = saved['target'] as String;
    }
    _display = SubtitleTranslationDisplay.values.firstWhere(
      (value) => value.name == saved['display'],
      orElse: () => SubtitleTranslationDisplay.translationOnly,
    );
  }

  Future<void> _persist() async {
    await _storage.saveData(RpKeysConstants.subtitleTranslationSettingsKey, {
      'source': _source,
      'target': _target,
      'display': _display.name,
    });
  }

  Future<void> _translate() async {
    final controller = SubtitleController.to;
    if (controller.currentSubtitleContent.isEmpty) {
      setState(() => _error = LocaleKeys.subtitleTranslationNoFile.tr);
      return;
    }
    setState(() {
      _working = true;
      _message = LocaleKeys.subtitleTranslationPreparing.tr;
      _error = null;
    });
    try {
      await _persist();
      final translated = await _translationService.translateSubtitle(
        controller.currentSubtitleContent,
        sourceLanguage: _source,
        targetLanguage: _target,
        display: _display,
      );
      await controller.applyTranslatedSubtitle(translated);
      if (mounted) {
        setState(() => _message = LocaleKeys.subtitleTranslationApplied.tr);
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _restoreOriginal() async {
    await SubtitleController.to.restoreOriginalSubtitle();
    if (mounted) {
      setState(() {
        _message = LocaleKeys.subtitleOriginalRestored.tr;
        _error = null;
      });
    }
  }

  Future<void> _onSourceChanged(String? value) async {
    if (value == null) return;
    setState(() => _source = value);
    try {
      await _persist();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  Future<void> _onTargetChanged(String? value) async {
    if (value == null) return;
    setState(() => _target = value);
    try {
      await _persist();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  Future<void> _onDisplayChanged(SubtitleTranslationDisplay? value) async {
    if (value == null) return;
    setState(() => _display = value);
    try {
      await _persist();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(LocaleKeys.subtitleTranslationTitle.tr),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(LocaleKeys.subtitleTranslationPrivacy.tr),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _source,
                    decoration: InputDecoration(
                      labelText: LocaleKeys.subtitleSourceLanguage.tr,
                    ),
                    items: _languageItems,
                    onChanged: _onSourceChanged,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _target,
                    decoration: InputDecoration(
                      labelText: LocaleKeys.subtitleTargetLanguage.tr,
                    ),
                    items: _languageItems,
                    onChanged: _onTargetChanged,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<SubtitleTranslationDisplay>(
              initialValue: _display,
              decoration: InputDecoration(
                labelText: LocaleKeys.subtitleTranslationDisplay.tr,
              ),
              items: [
                DropdownMenuItem(
                  value: SubtitleTranslationDisplay.translationOnly,
                  child: Text(LocaleKeys.subtitleTranslationOnly.tr),
                ),
                DropdownMenuItem(
                  value: SubtitleTranslationDisplay.originalThenTranslation,
                  child: Text(LocaleKeys.subtitleOriginalFirst.tr),
                ),
                DropdownMenuItem(
                  value: SubtitleTranslationDisplay.translationThenOriginal,
                  child: Text(LocaleKeys.subtitleTranslationFirst.tr),
                ),
              ],
              onChanged: _onDisplayChanged,
            ),
            if (_working || _message != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    if (_working)
                      const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    Expanded(
                      child: Text(
                        _message ?? '',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _working ? null : _restoreOriginal,
          child: Text(LocaleKeys.subtitleRestoreOriginal.tr),
        ),
        TextButton(
          onPressed: () => Get.back(),
          child: Text(LocaleKeys.cancel.tr),
        ),
        FilledButton.icon(
          onPressed: _working ? null : _translate,
          icon: const Icon(Icons.translate),
          label: Text(LocaleKeys.subtitleTranslate.tr),
        ),
      ],
    );
  }

  List<DropdownMenuItem<String>> get _languageItems => [
        for (final entry in _languages.entries)
          DropdownMenuItem(value: entry.key, child: Text(entry.value)),
      ];
}
