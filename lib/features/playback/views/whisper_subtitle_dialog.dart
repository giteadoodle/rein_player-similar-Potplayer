import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:rein_player/core/whisper_subtitle_service.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class WhisperSubtitleDialog extends StatefulWidget {
  const WhisperSubtitleDialog({super.key});

  @override
  State<WhisperSubtitleDialog> createState() => _WhisperSubtitleDialogState();
}

class _WhisperSubtitleDialogState extends State<WhisperSubtitleDialog> {
  static const _languages = ['auto', 'en', 'id'];

  final _storage = RpLocalStorage();
  final _service = WhisperSubtitleService();
  String _model = 'base';
  String _language = 'auto';
  String? _phase;
  String? _error;
  bool _working = false;

  @override
  void initState() {
    super.initState();
    final saved =
        _storage.readData<Map>(RpKeysConstants.whisperSubtitleSettingsKey);
    if (saved == null) return;
    final savedModel = saved['model'];
    if (WhisperModel.supported.any((model) => model.id == savedModel)) {
      _model = savedModel as String;
    }
    if (_languages.contains(saved['language'])) {
      _language = saved['language'] as String;
    }
  }

  Future<void> _generate() async {
    final controller = SubtitleController.to;
    final mediaPath = controller.localMediaPath;
    if (mediaPath == null) {
      setState(() => _error = LocaleKeys.subtitleWhisperLocalMediaRequired.tr);
      return;
    }
    setState(() {
      _working = true;
      _phase = 'downloading';
      _error = null;
    });
    try {
      await _storage.saveData(RpKeysConstants.whisperSubtitleSettingsKey, {
        'model': _model,
        'language': _language,
      });
      final content = await _service.generateSubtitle(
        mediaPath: mediaPath,
        modelId: _model,
        language: _language,
        onProgress: (phase) {
          if (mounted) setState(() => _phase = phase);
        },
      );
      await controller.loadSubtitleContent(
        '${p.basenameWithoutExtension(mediaPath)}-whisper.srt',
        content,
      );
      if (mounted) Get.back();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _working = false;
          _phase = null;
        });
      }
    }
  }

  String _phaseLabel() {
    return switch (_phase) {
      'downloading' => LocaleKeys.subtitleWhisperDownloading.tr,
      'converting' => LocaleKeys.subtitleWhisperConverting.tr,
      'transcribing' => LocaleKeys.subtitleWhisperTranscribing.tr,
      _ => '',
    };
  }

  String _languageLabel(String language) {
    return switch (language) {
      'auto' => LocaleKeys.subtitleWhisperAuto.tr,
      'en' => LocaleKeys.subtitleWhisperEnglish.tr,
      'id' => LocaleKeys.subtitleWhisperIndonesian.tr,
      _ => language,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(LocaleKeys.subtitleWhisperTitle.tr),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              LocaleKeys.subtitleWhisperPrivacy.tr,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _model,
              decoration: InputDecoration(
                labelText: LocaleKeys.subtitleWhisperModel.tr,
              ),
              items: WhisperModel.supported
                  .map(
                    (model) => DropdownMenuItem(
                      value: model.id,
                      child: Text('${model.displayName} (${model.size})'),
                    ),
                  )
                  .toList(),
              onChanged:
                  _working ? null : (value) => setState(() => _model = value!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _language,
              decoration: InputDecoration(
                labelText: LocaleKeys.subtitleWhisperLanguage.tr,
              ),
              items: _languages
                  .map(
                    (language) => DropdownMenuItem<String>(
                      value: language,
                      child: Text(_languageLabel(language)),
                    ),
                  )
                  .toList(),
              onChanged: _working
                  ? null
                  : (value) => setState(() => _language = value!),
            ),
            if (_working) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              Text(_phaseLabel()),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _working ? null : () => Get.back(),
          child: Text(LocaleKeys.cancel.tr),
        ),
        FilledButton(
          onPressed: _working ? null : _generate,
          child: Text(LocaleKeys.menuGenerateSubtitle.tr),
        ),
      ],
    );
  }
}
