import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:rein_player/core/open_subtitles_service.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class OnlineSubtitleSearchDialog extends StatefulWidget {
  const OnlineSubtitleSearchDialog({super.key});

  @override
  State<OnlineSubtitleSearchDialog> createState() =>
      _OnlineSubtitleSearchDialogState();
}

class _OnlineSubtitleSearchDialogState
    extends State<OnlineSubtitleSearchDialog> {
  static const _subtitleLanguages = <String, String>{
    'en': 'English',
    'id': 'Indonesian',
    'ar': 'Arabic',
    'de': 'German',
    'es': 'Spanish',
    'fr': 'French',
    'it': 'Italian',
    'ja': 'Japanese',
    'ko': 'Korean',
    'pt': 'Portuguese',
    'ru': 'Russian',
    'tr': 'Turkish',
    'uk': 'Ukrainian',
    'zh': 'Chinese',
  };

  final _queryController = TextEditingController();
  String _language = 'en';
  bool _searching = false;
  int? _downloadingFileId;
  String? _error;
  List<OpenSubtitleResult> _results = const [];

  @override
  void initState() {
    super.initState();
    final location = SubtitleController.to.currentMediaLocation;
    final uri = Uri.tryParse(location);
    final path = uri?.scheme == 'file' ? uri!.toFilePath() : location;
    _queryController.text = p.basenameWithoutExtension(path);
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() {
      _searching = true;
      _error = null;
      _results = const [];
    });
    try {
      final results = await OpenSubtitlesService.instance.search(
        query: _queryController.text,
        language: _language,
      );
      if (!mounted) return;
      setState(() => _results = results);
      if (results.isEmpty) {
        setState(() => _error = LocaleKeys.subtitleSearchNoResults.tr);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _download(OpenSubtitleResult result) async {
    setState(() {
      _downloadingFileId = result.fileId;
      _error = null;
    });
    try {
      final loaded = await SubtitleController.to.downloadOnlineSubtitle(result);
      if (mounted && loaded) Get.back();
    } finally {
      if (mounted) setState(() => _downloadingFileId = null);
    }
  }

  Future<void> _configure() async {
    await Get.dialog(const OpenSubtitleSettingsDialog());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(LocaleKeys.subtitleSearchTitle.tr),
      content: SizedBox(
        width: 520,
        height: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              LocaleKeys.subtitleProviderPrivacy.tr,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _queryController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: LocaleKeys.subtitleSearchHint.tr,
              ),
              onSubmitted: (_) => _search(),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _language,
              decoration: InputDecoration(
                labelText: LocaleKeys.subtitleLanguage.tr,
              ),
              items: [
                for (final language in _subtitleLanguages.entries)
                  DropdownMenuItem<String>(
                    value: language.key,
                    child: Text(language.value),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _language = value);
              },
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _configure,
                icon: const Icon(Icons.key),
                label: Text(LocaleKeys.subtitleConfigureProvider.tr),
              ),
            ),
            if (_searching) const LinearProgressIndicator(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (_results.isNotEmpty)
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _results.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final result = _results[index];
                    final isDownloading = _downloadingFileId == result.fileId;
                    return ListTile(
                      dense: true,
                      title: Text(
                        result.release.isEmpty
                            ? result.fileName
                            : result.release,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${result.language.toUpperCase()} · '
                        '${result.fileName} · ${result.downloadCount}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        tooltip: LocaleKeys.subtitleDownload.tr,
                        onPressed: _downloadingFileId == null
                            ? () => _download(result)
                            : null,
                        icon: isDownloading
                            ? const SizedBox.square(
                                dimension: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.download),
                      ),
                      onTap: _downloadingFileId == null
                          ? () => _download(result)
                          : null,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text(LocaleKeys.cancel.tr),
        ),
        FilledButton.icon(
          onPressed: _searching ? null : _search,
          icon: const Icon(Icons.search),
          label: Text(LocaleKeys.subtitleSearch.tr),
        ),
      ],
    );
  }
}

class OpenSubtitleSettingsDialog extends StatefulWidget {
  const OpenSubtitleSettingsDialog({super.key});

  @override
  State<OpenSubtitleSettingsDialog> createState() =>
      _OpenSubtitleSettingsDialogState();
}

class _OpenSubtitleSettingsDialogState
    extends State<OpenSubtitleSettingsDialog> {
  final _apiKeyController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _saving = false;
  bool _configured = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkConfiguration();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _checkConfiguration() async {
    try {
      final configured = await OpenSubtitlesService.instance.hasApiKey();
      if (mounted) setState(() => _configured = configured);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await OpenSubtitlesService.instance.saveCredentials(
        apiKey: _apiKeyController.text,
        username: _usernameController.text,
        password: _passwordController.text,
      );
      if (mounted) Get.back(result: true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(LocaleKeys.subtitleConfigureProvider.tr),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(LocaleKeys.subtitleProviderPrivacy.tr),
            const SizedBox(height: 12),
            TextField(
              controller: _apiKeyController,
              decoration: InputDecoration(
                labelText: LocaleKeys.subtitleApiKey.tr,
              ),
              obscureText: true,
            ),
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: LocaleKeys.subtitleAccountName.tr,
              ),
              autofillHints: const [AutofillHints.username],
            ),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: LocaleKeys.subtitleAccountPassword.tr,
              ),
              obscureText: true,
              autofillHints: const [AutofillHints.password],
            ),
            if (_configured)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(LocaleKeys.subtitleCredentialsSaved.tr),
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
          onPressed: () => Get.back(),
          child: Text(LocaleKeys.cancel.tr),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(LocaleKeys.confirm.tr),
        ),
      ],
    );
  }
}
