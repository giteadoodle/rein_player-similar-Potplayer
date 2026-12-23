import 'dart:convert';
import 'dart:io';

enum SubtitleProviderApi {
  openSubtitles,
  custom,
}

class SubtitleProviderApiConfig {
  final SubtitleProviderApi provider;
  final String apiKey;
  final String endpoint;
  final String username;
  final String password;
  final String authHeaderName;
  final String searchMethod;
  final String searchPath;
  final String searchTitleParameter;
  final String searchLanguageParameter;
  final String responseListPath;
  final String idField;
  final String nameField;
  final String languageField;
  final String fileNameField;
  final String downloadMethod;
  final String downloadPathTemplate;
  final String downloadLinkField;
  final String uploadPath;
  final bool useMultipartUpload;

  const SubtitleProviderApiConfig({
    this.provider = SubtitleProviderApi.openSubtitles,
    this.apiKey = '',
    this.endpoint = 'https://api.opensubtitles.com/api/v1',
    this.username = '',
    this.password = '',
    this.authHeaderName = 'Api-Key',
    this.searchMethod = 'GET',
    this.searchPath = '/subtitles',
    this.searchTitleParameter = 'query',
    this.searchLanguageParameter = 'languages',
    this.responseListPath = 'data',
    this.idField = 'file_id',
    this.nameField = 'release',
    this.languageField = 'language',
    this.fileNameField = 'file_name',
    this.downloadMethod = 'POST',
    this.downloadPathTemplate = '/download',
    this.downloadLinkField = 'link',
    this.uploadPath = '/subtitles',
    this.useMultipartUpload = true,
  });
}

class SubtitleProviderSearchResult {
  final String id;
  final String name;
  final String language;
  final String fileName;
  final Map<String, dynamic> raw;

  const SubtitleProviderSearchResult({
    required this.id,
    required this.name,
    required this.language,
    required this.fileName,
    required this.raw,
  });
}

class SubtitleProviderApiService {
  dynamic _mapValue(Map map, String dottedPath) {
    dynamic value = map;
    for (final key in dottedPath.split('.').where((key) => key.isNotEmpty)) {
      if (value is Map && value[key] != null) {
        value = value[key];
      } else if (value is List &&
          int.tryParse(key) != null &&
          value.length > int.parse(key)) {
        value = value[int.parse(key)];
      } else {
        return null;
      }
    }
    return value;
  }

  Future<dynamic> _send(
    String method,
    Uri uri,
    SubtitleProviderApiConfig config, {
    Object? body,
  }) async {
    final client = HttpClient();
    try {
      final request = await client.openUrl(method, uri);
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (config.apiKey.isNotEmpty) {
        request.headers.set(
          config.authHeaderName.isEmpty ? 'Api-Key' : config.authHeaderName,
          config.apiKey,
        );
      }
      if (body != null) {
        request.write(jsonEncode(body));
      }
      final response = await request.close();
      final text = await utf8.decoder.bind(response).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Provider API failed (${response.statusCode}): $text',
        );
      }
      return text.isEmpty ? null : jsonDecode(text);
    } finally {
      client.close(force: true);
    }
  }

  Future<List<SubtitleProviderSearchResult>> search({
    required String title,
    required String language,
    required SubtitleProviderApiConfig config,
  }) async {
    if (config.provider == SubtitleProviderApi.openSubtitles &&
        config.apiKey.isEmpty) {
      throw const HttpException(
        'OpenSubtitles API key is required for automatic search.',
      );
    }
    if (config.provider == SubtitleProviderApi.custom &&
        (config.endpoint.isEmpty || config.searchPath.isEmpty)) {
      throw const HttpException(
        'Custom provider endpoint and search path are required.',
      );
    }

    final uri = config.provider == SubtitleProviderApi.openSubtitles
        ? Uri.parse('${config.endpoint}/subtitles').replace(
            queryParameters: {
              'query': title,
              'languages': language.isEmpty ? 'en' : language,
            },
          )
        : Uri.parse('${config.endpoint}${config.searchPath}').replace(
            queryParameters: {
              config.searchTitleParameter: title,
              if (config.searchLanguageParameter.isNotEmpty)
                config.searchLanguageParameter:
                    language.isEmpty ? 'en' : language,
            },
          );
    final response = await _send(
      config.provider == SubtitleProviderApi.openSubtitles
          ? 'GET'
          : config.searchMethod,
      uri,
      config,
    );
    if (response is! Map) return [];
    dynamic data = response;
    if (config.provider == SubtitleProviderApi.openSubtitles) {
      data = response['data'];
    } else {
      for (final key in config.responseListPath
          .split('.')
          .where((key) => key.isNotEmpty)) {
        if (data is Map && data[key] != null) {
          data = data[key];
        } else {
          data = null;
          break;
        }
      }
    }
    if (data is! List) return [];
    return data
        .map<SubtitleProviderSearchResult>((item) {
          final map = item as Map;
          if (config.provider == SubtitleProviderApi.custom) {
            final id = _mapValue(map, config.idField)?.toString() ?? '';
            final name = _mapValue(map, config.nameField)?.toString() ?? '';
            final language =
                _mapValue(map, config.languageField)?.toString() ?? '';
            final fileName =
                _mapValue(map, config.fileNameField)?.toString() ?? '';
            return SubtitleProviderSearchResult(
              id: id,
              name: name,
              language: language,
              fileName: fileName,
              raw: Map<String, dynamic>.from(map),
            );
          }
          final attributes = map['attributes'] as Map?;
          final files = attributes?['files'] as List?;
          final firstFile =
              files?.isNotEmpty == true ? files!.first as Map : null;
          return SubtitleProviderSearchResult(
            id: firstFile?['file_id']?.toString() ??
                attributes?['id']?.toString() ??
                '',
            name: attributes?['release']?.toString() ??
                attributes?['title']?.toString() ??
                '',
            language: attributes?['language']?.toString() ?? '',
            fileName: firstFile?['file_name']?.toString() ?? '',
            raw: Map<String, dynamic>.from(map),
          );
        })
        .where((result) => result.id.isNotEmpty)
        .toList();
  }

  Future<String> download({
    required String fileId,
    required SubtitleProviderApiConfig config,
  }) async {
    if (config.provider == SubtitleProviderApi.openSubtitles &&
        config.apiKey.isEmpty) {
      throw const HttpException(
        'OpenSubtitles API key is required for automatic download.',
      );
    }

    dynamic response;
    if (config.provider == SubtitleProviderApi.openSubtitles) {
      response = await _send(
        'POST',
        Uri.parse('${config.endpoint}/download'),
        config,
        body: {'file_id': int.tryParse(fileId) ?? fileId},
      );
    } else {
      final template = config.downloadPathTemplate.replaceAll('{id}', fileId);
      final uri = Uri.parse('${config.endpoint}$template');
      response = await _send(
        config.downloadMethod,
        uri,
        config,
        body: config.downloadMethod.toUpperCase() == 'POST'
            ? {'id': fileId}
            : null,
      );
    }
    if (response is! Map) {
      throw const HttpException('Provider returned an invalid response.');
    }
    final link = config.provider == SubtitleProviderApi.openSubtitles
        ? response['link']?.toString()
        : _mapValue(
            response is Map ? response : <String, dynamic>{},
            config.downloadLinkField,
          )?.toString();
    if (link == null || link.isEmpty) {
      throw const HttpException(
          'Provider response did not contain a download link.');
    }
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(link));
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Subtitle download failed (${response.statusCode})',
        );
      }
      return await utf8.decoder.bind(response).join();
    } finally {
      client.close(force: true);
    }
  }

  Future<void> upload({
    required String subtitlePath,
    required String movieHash,
    required String movieName,
    required String language,
    required SubtitleProviderApiConfig config,
  }) async {
    if (config.provider == SubtitleProviderApi.openSubtitles &&
        config.apiKey.isEmpty) {
      throw const HttpException(
        'OpenSubtitles API key is required for automatic upload.',
      );
    }

    final file = File(subtitlePath);
    if (!await file.exists()) {
      throw FileSystemException('Subtitle file missing', subtitlePath);
    }
    final bytes = await file.readAsBytes();
    final boundary = 'reinplayer-${DateTime.now().millisecondsSinceEpoch}';
    final client = HttpClient();
    try {
      final request = await client.postUrl(
        Uri.parse(
          '${config.endpoint}'
          '${config.provider == SubtitleProviderApi.openSubtitles ? '/subtitles' : config.uploadPath}',
        ),
      );
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (config.apiKey.isNotEmpty) {
        request.headers.set(
          config.authHeaderName.isEmpty ? 'Api-Key' : config.authHeaderName,
          config.apiKey,
        );
      }
      request.headers.contentType = ContentType(
        'multipart',
        'form-data',
        parameters: {'boundary': boundary},
      );
      final fields = <String, String>{
        'moviehash': movieHash,
        'moviename': movieName,
        'sub_languageid': language.isEmpty ? 'eng' : language,
      };
      for (final entry in fields.entries) {
        request.write('--$boundary\r\n');
        request.write(
          'Content-Disposition: form-data; name="${entry.key}"\r\n\r\n',
        );
        request.write('${entry.value}\r\n');
      }
      request.write('--$boundary\r\n');
      request.write(
        'Content-Disposition: form-data; name="sub_file"; '
        'filename="${file.uri.pathSegments.last}"\r\n',
      );
      request.write(
        'Content-Type: application/x-subrip\r\n\r\n',
      );
      request.add(bytes);
      request.write('\r\n--$boundary--\r\n');

      final response = await request.close();
      final text = await utf8.decoder.bind(response).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Subtitle upload failed (${response.statusCode}): $text',
        );
      }
    } finally {
      client.close(force: true);
    }
  }
}
