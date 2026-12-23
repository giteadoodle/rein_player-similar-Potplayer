import 'dart:convert';
import 'dart:io';

enum SubtitleTranslationProvider {
  libreTranslate,
  lmStudio,
  deepl,
  google,
  microsoft,
  yandex,
}

class SubtitleTranslationConfig {
  final SubtitleTranslationProvider provider;
  final String endpoint;
  final String apiKey;
  final String region;
  final String sourceLanguage;
  final String targetLanguage;
  final String model;

  const SubtitleTranslationConfig({
    this.provider = SubtitleTranslationProvider.lmStudio,
    this.endpoint = 'http://127.0.0.1:1234',
    this.apiKey = '',
    this.region = '',
    this.sourceLanguage = 'auto',
    this.targetLanguage = 'en',
    this.model = 'local-model',
  });
}

class SubtitleTranslationService {
  Future<String> translate(
    String text,
    SubtitleTranslationConfig config,
  ) async {
    if (text.trim().isEmpty) {
      return '';
    }

    switch (config.provider) {
      case SubtitleTranslationProvider.libreTranslate:
        return _postLibreTranslate(text, config);
      case SubtitleTranslationProvider.lmStudio:
        return _postLmStudio(text, config);
      case SubtitleTranslationProvider.deepl:
        return _postDeepL(text, config);
      case SubtitleTranslationProvider.google:
        return _postGoogle(text, config);
      case SubtitleTranslationProvider.microsoft:
        return _postMicrosoft(text, config);
      case SubtitleTranslationProvider.yandex:
        return _postYandex(text, config);
    }
  }

  Uri _uri(String endpoint, String path) {
    final base = endpoint.endsWith('/')
        ? endpoint.substring(0, endpoint.length - 1)
        : endpoint;
    return Uri.parse('$base$path');
  }

  Future<dynamic> _post(Uri uri, dynamic body,
      {Map<String, String>? headers}) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(uri);
      request.headers.contentType = ContentType.json;
      headers?.forEach(request.headers.set);
      request.write(jsonEncode(body));
      final response = await request.close();
      final responseBody = await utf8.decoder.bind(response).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Translation request failed (${response.statusCode}): $responseBody',
        );
      }
      return jsonDecode(responseBody);
    } finally {
      client.close(force: true);
    }
  }

  Future<String> _postLibreTranslate(
    String text,
    SubtitleTranslationConfig config,
  ) async {
    final body = <String, dynamic>{
      'q': text,
      'source':
          config.sourceLanguage == 'auto' ? 'auto' : config.sourceLanguage,
      'target': config.targetLanguage,
      'format': 'text',
    };
    if (config.apiKey.isNotEmpty) {
      body['api_key'] = config.apiKey;
    }
    final response = await _post(
      _uri(config.endpoint, '/translate'),
      body,
    ) as Map<String, dynamic>;
    return response['translatedText']?.toString() ?? '';
  }

  Future<String> _postLmStudio(
    String text,
    SubtitleTranslationConfig config,
  ) async {
    final body = <String, dynamic>{
      'model': config.model,
      'temperature': 0,
      'messages': [
        {
          'role': 'system',
          'content':
              'Translate subtitle text to ${config.targetLanguage}. Preserve names and punctuation. Return only the translation.',
        },
        {'role': 'user', 'content': text},
      ],
    };
    final headers = config.apiKey.isNotEmpty
        ? <String, String>{'Authorization': 'Bearer ${config.apiKey}'}
        : null;
    final response = await _post(
      _uri(config.endpoint, '/v1/chat/completions'),
      body,
      headers: headers,
    ) as Map<String, dynamic>;
    final choices = response['choices'] as List?;
    if (choices == null || choices.isEmpty) {
      return '';
    }
    final message = choices.first['message'] as Map?;
    return message?['content']?.toString().trim() ?? '';
  }

  Future<String> _postDeepL(
    String text,
    SubtitleTranslationConfig config,
  ) async {
    final endpoint = config.endpoint.isEmpty
        ? 'https://api-free.deepl.com'
        : config.endpoint;
    final body = <String, dynamic>{
      'text': [text],
      'target_lang': config.targetLanguage.toUpperCase(),
    };
    if (config.sourceLanguage != 'auto') {
      body['source_lang'] = config.sourceLanguage.toUpperCase();
    }
    final response = await _post(
      _uri(endpoint, '/v2/translate'),
      body,
      headers: {'Authorization': 'DeepL-Auth-Key ${config.apiKey}'},
    ) as Map<String, dynamic>;
    final translations = response['translations'] as List?;
    if (translations == null || translations.isEmpty) {
      return '';
    }
    return translations.first['text']?.toString() ?? '';
  }

  Future<String> _postGoogle(
    String text,
    SubtitleTranslationConfig config,
  ) async {
    final endpoint = config.endpoint.isEmpty
        ? 'https://translation.googleapis.com'
        : config.endpoint;
    final body = <String, dynamic>{
      'q': [text],
      'target': config.targetLanguage,
      'format': 'text',
    };
    if (config.sourceLanguage != 'auto') {
      body['source'] = config.sourceLanguage;
    }
    final response = await _post(
      _uri(endpoint,
          '/language/translate/v2?key=${Uri.encodeComponent(config.apiKey)}'),
      body,
    ) as Map<String, dynamic>;
    final data = response['data'] as Map?;
    final translations = data?['translations'] as List?;
    if (translations == null || translations.isEmpty) {
      return '';
    }
    return translations.first['translatedText']?.toString() ?? '';
  }

  Future<String> _postMicrosoft(
    String text,
    SubtitleTranslationConfig config,
  ) async {
    final endpoint = config.endpoint.isEmpty
        ? 'https://api.cognitive.microsofttranslator.com'
        : config.endpoint;
    final uri = _uri(
      endpoint,
      '/translate?api-version=3.0&to=${Uri.encodeComponent(config.targetLanguage)}',
    );
    final headers = <String, String>{
      'Ocp-Apim-Subscription-Key': config.apiKey,
      if (config.region.isNotEmpty)
        'Ocp-Apim-Subscription-Region': config.region,
    };
    final response = await _post(
      uri,
      [
        {'text': text},
      ],
      headers: headers,
    ) as List;
    if (response.isEmpty) {
      return '';
    }
    final translations = response.first['translations'] as List?;
    if (translations == null || translations.isEmpty) {
      return '';
    }
    return translations.first['text']?.toString() ?? '';
  }

  Future<String> _postYandex(
    String text,
    SubtitleTranslationConfig config,
  ) async {
    final endpoint = config.endpoint.isEmpty
        ? 'https://translate.api.cloud.yandex.net'
        : config.endpoint;
    final response = await _post(
      _uri(endpoint, '/translate/v2/translate'),
      {
        'texts': [text],
        'targetLanguageCode': config.targetLanguage
      },
      headers: {'Authorization': 'Api-Key ${config.apiKey}'},
    ) as Map<String, dynamic>;
    final translations = response['translations'] as List?;
    if (translations == null || translations.isEmpty) {
      return '';
    }
    return translations.first['text']?.toString() ?? '';
  }

  String translateSubtitleCue(String cue, SubtitleTranslationConfig config) {
    // Kept for cue-level callers that add timing and HTML preservation later.
    return cue;
  }

  Future<String> translateSubtitleFile(
    String subtitle,
    SubtitleTranslationConfig config,
  ) async {
    final blocks = subtitle.split(RegExp(r'\n\s*\n'));
    if (blocks.length == 1) {
      return translate(subtitle, config);
    }

    final translatedBlocks = <String>[];
    for (final block in blocks) {
      final lines = block.split('\n');
      final timingIndex = lines.indexWhere((line) => line.contains('-->'));
      if (timingIndex < 0) {
        if (lines.every((line) => line.trim().isEmpty)) {
          continue;
        }
        translatedBlocks.add(
          await translate(lines.join('\n'), config),
        );
        continue;
      }

      final prefix = lines.take(timingIndex + 1).join('\n');
      final cueText = lines.skip(timingIndex + 1).join('\n');
      final translatedCue = await translate(cueText, config);
      translatedBlocks.add('$prefix\n$translatedCue');
    }
    return translatedBlocks.join('\n\n');
  }
}
