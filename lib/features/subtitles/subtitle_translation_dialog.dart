import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/subtitles/subtitle_translation_service.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';

class SubtitleTranslationDialog extends StatefulWidget {
  final String sourceText;
  final ValueChanged<String> onTranslated;

  const SubtitleTranslationDialog({
    super.key,
    required this.sourceText,
    required this.onTranslated,
  });

  @override
  State<SubtitleTranslationDialog> createState() =>
      _SubtitleTranslationDialogState();
}

class _SubtitleTranslationDialogState extends State<SubtitleTranslationDialog> {
  SubtitleTranslationProvider provider = SubtitleTranslationProvider.lmStudio;
  final endpointController =
      TextEditingController(text: 'http://127.0.0.1:1234');
  final apiKeyController = TextEditingController();
  final regionController = TextEditingController();
  final sourceController = TextEditingController(text: 'auto');
  final targetController = TextEditingController(text: 'en');
  final modelController = TextEditingController(text: 'local-model');
  final storage = RpLocalStorage();
  bool loading = false;
  String error = '';
  String preview = '';

  @override
  void initState() {
    super.initState();
    final saved = storage.readData<Map<String, dynamic>>(
      RpKeysConstants.subtitleTranslationConfigKey,
    );
    if (saved != null) {
      provider =
          SubtitleTranslationProvider.values[(saved['provider'] as int?) ?? 1];
      endpointController.text =
          saved['endpoint']?.toString() ?? endpointController.text;
      apiKeyController.text = saved['apiKey']?.toString() ?? '';
      regionController.text = saved['region']?.toString() ?? '';
      sourceController.text = saved['sourceLanguage']?.toString() ?? 'auto';
      targetController.text = saved['targetLanguage']?.toString() ?? 'en';
      modelController.text = saved['model']?.toString() ?? 'local-model';
    }
  }

  @override
  void dispose() {
    endpointController.dispose();
    apiKeyController.dispose();
    regionController.dispose();
    sourceController.dispose();
    targetController.dispose();
    modelController.dispose();
    super.dispose();
  }

  Future<void> _translate() async {
    setState(() {
      loading = true;
      error = '';
      preview = '';
    });

    await storage.saveData(RpKeysConstants.subtitleTranslationConfigKey, {
      'provider': provider.index,
      'endpoint': endpointController.text.trim(),
      'apiKey': apiKeyController.text.trim(),
      'region': regionController.text.trim(),
      'sourceLanguage': sourceController.text.trim(),
      'targetLanguage': targetController.text.trim(),
      'model': modelController.text.trim(),
    });

    try {
      final result = await SubtitleTranslationService().translateSubtitleFile(
        widget.sourceText,
        SubtitleTranslationConfig(
          provider: provider,
          endpoint: endpointController.text.trim(),
          apiKey: apiKeyController.text.trim(),
          region: regionController.text.trim(),
          sourceLanguage: sourceController.text.trim(),
          targetLanguage: targetController.text.trim(),
          model: modelController.text.trim(),
        ),
      );
      if (!mounted) return;
      setState(() {
        preview = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Subtitle Translation'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<SubtitleTranslationProvider>(
                value: provider,
                items: const [
                  DropdownMenuItem(
                    value: SubtitleTranslationProvider.libreTranslate,
                    child: Text('LibreTranslate'),
                  ),
                  DropdownMenuItem(
                    value: SubtitleTranslationProvider.lmStudio,
                    child: Text('LM Studio'),
                  ),
                  DropdownMenuItem(
                    value: SubtitleTranslationProvider.deepl,
                    child: Text('DeepL'),
                  ),
                  DropdownMenuItem(
                    value: SubtitleTranslationProvider.google,
                    child: Text('Google Cloud Translation'),
                  ),
                  DropdownMenuItem(
                    value: SubtitleTranslationProvider.microsoft,
                    child: Text('Microsoft Translator'),
                  ),
                  DropdownMenuItem(
                    value: SubtitleTranslationProvider.yandex,
                    child: Text('Yandex'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => provider = value);
                },
                decoration: const InputDecoration(labelText: 'Provider'),
              ),
              TextField(
                controller: endpointController,
                decoration: const InputDecoration(labelText: 'API/Server URL'),
              ),
              TextField(
                controller: apiKeyController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'API key'),
              ),
              TextField(
                controller: regionController,
                decoration: const InputDecoration(
                  labelText: 'Region (Microsoft only)',
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: sourceController,
                      decoration:
                          const InputDecoration(labelText: 'Source language'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: targetController,
                      decoration:
                          const InputDecoration(labelText: 'Target language'),
                    ),
                  ),
                ],
              ),
              TextField(
                controller: modelController,
                decoration: const InputDecoration(
                  labelText: 'LM Studio model',
                ),
              ),
              if (loading) ...[
                const SizedBox(height: 16),
                const CircularProgressIndicator(),
              ],
              if (error.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(error, style: const TextStyle(color: Colors.red)),
              ],
              if (preview.isNotEmpty) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Preview:',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const SizedBox(height: 4),
                Text(preview),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: loading ? null : _translate,
          child: const Text('Translate'),
        ),
        if (preview.isNotEmpty)
          ElevatedButton(
            onPressed: () {
              widget.onTranslated(preview);
              Get.back();
            },
            child: const Text('Apply'),
          ),
      ],
    );
  }
}
