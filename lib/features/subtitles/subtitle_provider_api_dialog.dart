import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/subtitles/subtitle_provider_api_service.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';

class SubtitleProviderApiDialog extends StatefulWidget {
  final String title;
  final String mediaLocation;
  final ValueChanged<String> onDownloaded;

  const SubtitleProviderApiDialog({
    super.key,
    required this.title,
    required this.mediaLocation,
    required this.onDownloaded,
  });

  @override
  State<SubtitleProviderApiDialog> createState() =>
      _SubtitleProviderApiDialogState();
}

class _SubtitleProviderApiDialogState extends State<SubtitleProviderApiDialog> {
  final storage = RpLocalStorage();
  final apiKeyController = TextEditingController();
  final endpointController = TextEditingController(
    text: 'https://api.opensubtitles.com/api/v1',
  );
  final languageController = TextEditingController(text: 'en');
  final titleController = TextEditingController();
  SubtitleProviderApi provider = SubtitleProviderApi.openSubtitles;
  final authHeaderController = TextEditingController(text: 'Api-Key');
  final searchMethodController = TextEditingController(text: 'GET');
  final searchPathController = TextEditingController(text: '/subtitles');
  final titleParamController = TextEditingController(text: 'query');
  final languageParamController = TextEditingController(text: 'languages');
  final listPathController = TextEditingController(text: 'data');
  final idFieldController = TextEditingController(text: 'id');
  final nameFieldController = TextEditingController(text: 'name');
  final languageFieldController = TextEditingController(text: 'language');
  final fileNameFieldController = TextEditingController(text: 'file_name');
  final downloadMethodController = TextEditingController(text: 'POST');
  final downloadPathController = TextEditingController(text: '/download/{id}');
  final downloadLinkController = TextEditingController(text: 'link');
  final uploadPathController = TextEditingController(text: '/subtitles');
  bool loading = false;
  String error = '';
  List<SubtitleProviderSearchResult> results = [];

  @override
  void initState() {
    super.initState();
    titleController.text = widget.title;
    apiKeyController.text = storage.readData<String>(
          RpKeysConstants.subtitleProviderApiKey,
        ) ??
        '';
    endpointController.text = storage.readData<String>(
          RpKeysConstants.subtitleProviderEndpointKey,
        ) ??
        endpointController.text;
    provider = SubtitleProviderApi
        .values[storage.readData<int>('subtitleProviderMode') ?? 0];
    authHeaderController.text =
        storage.readData<String>('subtitleProviderAuthHeader') ?? 'Api-Key';
    searchMethodController.text =
        storage.readData<String>('subtitleProviderSearchMethod') ?? 'GET';
    searchPathController.text =
        storage.readData<String>('subtitleProviderSearchPath') ?? '/subtitles';
    titleParamController.text =
        storage.readData<String>('subtitleProviderTitleParam') ?? 'query';
    languageParamController.text =
        storage.readData<String>('subtitleProviderLanguageParam') ??
            'languages';
    listPathController.text =
        storage.readData<String>('subtitleProviderListPath') ?? 'data';
    idFieldController.text =
        storage.readData<String>('subtitleProviderIdField') ?? 'id';
    nameFieldController.text =
        storage.readData<String>('subtitleProviderNameField') ?? 'name';
    languageFieldController.text =
        storage.readData<String>('subtitleProviderLanguageField') ?? 'language';
    fileNameFieldController.text =
        storage.readData<String>('subtitleProviderFileNameField') ??
            'file_name';
    downloadMethodController.text =
        storage.readData<String>('subtitleProviderDownloadMethod') ?? 'POST';
    downloadPathController.text =
        storage.readData<String>('subtitleProviderDownloadPath') ??
            '/download/{id}';
    downloadLinkController.text =
        storage.readData<String>('subtitleProviderDownloadLink') ?? 'link';
    uploadPathController.text =
        storage.readData<String>('subtitleProviderUploadPath') ?? '/subtitles';
  }

  @override
  void dispose() {
    apiKeyController.dispose();
    endpointController.dispose();
    languageController.dispose();
    titleController.dispose();
    authHeaderController.dispose();
    searchMethodController.dispose();
    searchPathController.dispose();
    titleParamController.dispose();
    languageParamController.dispose();
    listPathController.dispose();
    idFieldController.dispose();
    nameFieldController.dispose();
    languageFieldController.dispose();
    fileNameFieldController.dispose();
    downloadMethodController.dispose();
    downloadPathController.dispose();
    downloadLinkController.dispose();
    uploadPathController.dispose();
    super.dispose();
  }

  SubtitleProviderApiConfig get config => SubtitleProviderApiConfig(
        provider: provider,
        apiKey: apiKeyController.text.trim(),
        endpoint: endpointController.text.trim(),
        authHeaderName: authHeaderController.text.trim(),
        searchMethod: searchMethodController.text.trim().isEmpty
            ? 'GET'
            : searchMethodController.text.trim().toUpperCase(),
        searchPath: searchPathController.text.trim(),
        searchTitleParameter: titleParamController.text.trim(),
        searchLanguageParameter: languageParamController.text.trim(),
        responseListPath: listPathController.text.trim(),
        idField: idFieldController.text.trim(),
        nameField: nameFieldController.text.trim(),
        languageField: languageFieldController.text.trim(),
        fileNameField: fileNameFieldController.text.trim(),
        downloadMethod: downloadMethodController.text.trim().isEmpty
            ? 'POST'
            : downloadMethodController.text.trim().toUpperCase(),
        downloadPathTemplate: downloadPathController.text.trim(),
        downloadLinkField: downloadLinkController.text.trim(),
        uploadPath: uploadPathController.text.trim(),
      );

  Future<void> _saveConfig() async {
    await storage.saveData(
      RpKeysConstants.subtitleProviderApiKey,
      apiKeyController.text.trim(),
    );
    await storage.saveData(
      RpKeysConstants.subtitleProviderEndpointKey,
      endpointController.text.trim(),
    );
    await storage.saveData('subtitleProviderMode', provider.index);
    await storage.saveData(
      'subtitleProviderAuthHeader',
      authHeaderController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderSearchMethod',
      searchMethodController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderSearchPath',
      searchPathController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderTitleParam',
      titleParamController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderLanguageParam',
      languageParamController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderListPath',
      listPathController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderIdField',
      idFieldController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderNameField',
      nameFieldController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderLanguageField',
      languageFieldController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderFileNameField',
      fileNameFieldController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderDownloadMethod',
      downloadMethodController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderDownloadPath',
      downloadPathController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderDownloadLink',
      downloadLinkController.text.trim(),
    );
    await storage.saveData(
      'subtitleProviderUploadPath',
      uploadPathController.text.trim(),
    );
  }

  Future<void> _search() async {
    setState(() {
      loading = true;
      error = '';
      results = [];
    });
    await _saveConfig();
    try {
      final found = await SubtitleProviderApiService().search(
        title: titleController.text.trim(),
        language: languageController.text.trim(),
        config: config,
      );
      if (!mounted) return;
      setState(() {
        results = found;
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

  Future<void> _download(
    SubtitleProviderSearchResult result,
  ) async {
    setState(() {
      loading = true;
      error = '';
    });
    await _saveConfig();
    try {
      final content = await SubtitleProviderApiService().download(
        fileId: result.id,
        config: config,
      );
      widget.onDownloaded(content);
      if (!mounted) return;
      Get.back();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _upload() async {
    await _saveConfig();
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['srt', 'vtt', 'ass', 'ssa'],
      allowMultiple: false,
    );
    if (result == null || result.files.single.path == null) {
      return;
    }
    setState(() {
      loading = true;
      error = '';
    });
    try {
      await SubtitleProviderApiService().upload(
        subtitlePath: result.files.single.path!,
        movieHash: '',
        movieName: titleController.text.trim(),
        language: languageController.text.trim(),
        config: config,
      );
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'Upload request completed';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('OpenSubtitles API'),
      content: SizedBox(
        width: 620,
        height: 520,
        child: Column(
          children: [
            DropdownButtonFormField<SubtitleProviderApi>(
              value: provider,
              items: const [
                DropdownMenuItem(
                  value: SubtitleProviderApi.openSubtitles,
                  child: Text('OpenSubtitles preset'),
                ),
                DropdownMenuItem(
                  value: SubtitleProviderApi.custom,
                  child: Text('Custom provider'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => provider = value);
                }
              },
              decoration: const InputDecoration(labelText: 'Provider mode'),
            ),
            TextField(
              controller: apiKeyController,
              obscureText: true,
              decoration:
                  const InputDecoration(labelText: 'OpenSubtitles API key'),
            ),
            TextField(
              controller: endpointController,
              decoration: const InputDecoration(labelText: 'API endpoint'),
            ),
            if (provider == SubtitleProviderApi.custom) ...[
              TextField(
                controller: authHeaderController,
                decoration: const InputDecoration(
                  labelText: 'API key header name',
                ),
              ),
              Row(
                children: [
                  SizedBox(
                    width: 110,
                    child: TextField(
                      controller: searchMethodController,
                      decoration:
                          const InputDecoration(labelText: 'Search method'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: searchPathController,
                      decoration:
                          const InputDecoration(labelText: 'Search path'),
                    ),
                  ),
                ],
              ),
              TextField(
                controller: listPathController,
                decoration: const InputDecoration(
                  labelText: 'Response list JSON path',
                  hintText: 'data or results',
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: titleParamController,
                      decoration: const InputDecoration(
                        labelText: 'Title query parameter',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: languageParamController,
                      decoration: const InputDecoration(
                        labelText: 'Language query parameter',
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: idFieldController,
                      decoration: const InputDecoration(labelText: 'ID field'),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: nameFieldController,
                      decoration:
                          const InputDecoration(labelText: 'Title field'),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: languageFieldController,
                      decoration:
                          const InputDecoration(labelText: 'Language field'),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: fileNameFieldController,
                      decoration:
                          const InputDecoration(labelText: 'File name field'),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  SizedBox(
                    width: 110,
                    child: TextField(
                      controller: downloadMethodController,
                      decoration:
                          const InputDecoration(labelText: 'Download method'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: downloadPathController,
                      decoration: const InputDecoration(
                        labelText: 'Download path ({id})',
                      ),
                    ),
                  ),
                ],
              ),
              TextField(
                controller: downloadLinkController,
                decoration: const InputDecoration(
                  labelText: 'Download link JSON field',
                ),
              ),
              TextField(
                controller: uploadPathController,
                decoration: const InputDecoration(labelText: 'Upload path'),
              ),
            ],
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: languageController,
                    decoration: const InputDecoration(labelText: 'Language'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (loading) const LinearProgressIndicator(),
            if (error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(error),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final result = results[index];
                  return ListTile(
                    title: Text(
                      result.name.isEmpty ? result.fileName : result.name,
                    ),
                    subtitle: Text(
                      '${result.language} - ${result.fileName}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Download',
                      onPressed: loading ? null : () => _download(result),
                      icon: const Icon(Icons.download),
                    ),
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
          child: const Text('Close'),
        ),
        OutlinedButton(
          onPressed: loading ? null : _upload,
          child: const Text('Upload'),
        ),
        ElevatedButton(
          onPressed: loading ? null : _search,
          child: const Text('Search'),
        ),
      ],
    );
  }
}
