import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:rein_player/core/subtitle_secret_store.dart';

class OpenSubtitleResult {
  const OpenSubtitleResult({
    required this.fileId,
    required this.fileName,
    required this.language,
    required this.release,
    required this.downloadCount,
  });

  final int fileId;
  final String fileName;
  final String language;
  final String release;
  final int downloadCount;

  factory OpenSubtitleResult.fromJson(Map<String, dynamic> json) {
    final attributes = json['attributes'];
    if (attributes is! Map<String, dynamic>) {
      throw const FormatException('OpenSubtitles result has no attributes.');
    }
    final files = attributes['files'];
    if (files is! List || files.isEmpty || files.first is! Map) {
      throw const FormatException(
          'OpenSubtitles result has no downloadable file.');
    }
    final file = files.first as Map;
    final fileId = file['file_id'];
    final fileName = file['file_name'];
    if (fileId is! num || fileName is! String || fileName.isEmpty) {
      throw const FormatException('OpenSubtitles returned an invalid file.');
    }
    return OpenSubtitleResult(
      fileId: fileId.toInt(),
      fileName: fileName,
      language: attributes['language'] as String? ?? '',
      release: attributes['release'] as String? ?? '',
      downloadCount: (attributes['download_count'] as num?)?.toInt() ?? 0,
    );
  }
}

typedef OpenSubtitleRequestHandler = Future<OpenSubtitleHttpResponse> Function(
  String method,
  Uri uri,
  Map<String, String> headers,
  String? body,
);

class OpenSubtitlesService {
  OpenSubtitlesService({
    HttpClient Function()? clientFactory,
    Uri? apiBaseUri,
    SubtitleCredentialsStore? secrets,
    OpenSubtitleRequestHandler? requestHandler,
  })  : _clientFactory = clientFactory ?? HttpClient.new,
        _apiBaseUri =
            apiBaseUri ?? Uri.parse('https://api.opensubtitles.com/api/v1/'),
        _secrets = secrets ?? SubtitleSecretStore(),
        _requestHandler = requestHandler;

  static final instance = OpenSubtitlesService();

  static const _apiKeyAccount = 'opensubtitles-api-key';
  static const _usernameAccount = 'opensubtitles-username';
  static const _passwordAccount = 'opensubtitles-password';
  static const _userAgent = 'ReinPlayer v1.1.0';
  static const _maxResponseBytes = 16 * 1024 * 1024;

  final HttpClient Function() _clientFactory;
  final Uri _apiBaseUri;
  final SubtitleCredentialsStore _secrets;
  final OpenSubtitleRequestHandler? _requestHandler;
  String? _accessToken;

  Future<void> saveCredentials({
    required String apiKey,
    required String username,
    required String password,
  }) async {
    if (apiKey.trim().isEmpty || username.trim().isEmpty || password.isEmpty) {
      throw const FormatException(
        'An API key, username, and password are required.',
      );
    }
    await _secrets.store(_apiKeyAccount, apiKey.trim());
    await _secrets.store(_usernameAccount, username.trim());
    await _secrets.store(_passwordAccount, password);
    _accessToken = null;
  }

  Future<bool> hasApiKey() async =>
      (await _secrets.read(_apiKeyAccount)) != null;

  Future<List<OpenSubtitleResult>> search({
    required String query,
    required String language,
  }) async {
    final cleanedQuery = query.trim().toLowerCase();
    if (cleanedQuery.isEmpty) {
      throw const FormatException('Enter a title to search for.');
    }
    final apiKey = await _requiredSecret(_apiKeyAccount, 'API key');
    final uri = _apiBaseUri.resolve('subtitles').replace(
      queryParameters: {
        'query': cleanedQuery,
        if (language.isNotEmpty) 'languages': language.toLowerCase(),
      },
    );
    final response = await _send(
      'GET',
      uri,
      headers: {'Api-Key': apiKey},
    );
    final decoded = _decodeJson(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(_errorMessage(decoded, response.statusCode),
          uri: uri);
    }
    final data = decoded['data'];
    if (data is! List) {
      throw const FormatException(
          'OpenSubtitles returned an invalid search response.');
    }
    return data
        .whereType<Map>()
        .map((item) => OpenSubtitleResult.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList(growable: false);
  }

  Future<DownloadedSubtitle> download(OpenSubtitleResult result) async {
    final apiKey = await _requiredSecret(_apiKeyAccount, 'API key');
    final token = await _ensureAccessToken(apiKey);
    final response = await _send(
      'POST',
      _apiBaseUri.resolve('download'),
      headers: {
        'Api-Key': apiKey,
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'file_id': result.fileId}),
    );
    final decoded = _decodeJson(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        _errorMessage(decoded, response.statusCode),
        uri: _apiBaseUri.resolve('download'),
      );
    }
    final link = decoded['link'];
    final fileName = decoded['file_name'];
    if (link is! String || fileName is! String || fileName.isEmpty) {
      throw FormatException(_errorMessage(decoded, response.statusCode));
    }
    final downloadUri = Uri.tryParse(link);
    if (downloadUri == null ||
        downloadUri.scheme != 'https' ||
        downloadUri.host.isEmpty) {
      throw const FormatException(
        'OpenSubtitles returned an unsafe download URL.',
      );
    }
    final fileResponse = await _send(
      'GET',
      downloadUri,
      followHttpsRedirects: true,
    );
    if (fileResponse.statusCode < 200 || fileResponse.statusCode >= 300) {
      throw HttpException(
        'Subtitle download failed with HTTP ${fileResponse.statusCode}.',
        uri: downloadUri,
      );
    }
    final content = utf8.decode(fileResponse.bytes, allowMalformed: true);
    if (content.trim().isEmpty) {
      throw const FormatException('The downloaded subtitle file is empty.');
    }
    return DownloadedSubtitle(fileName: fileName, content: content);
  }

  Future<String> _ensureAccessToken(String apiKey) async {
    if (_accessToken != null) return _accessToken!;
    final username = await _requiredSecret(_usernameAccount, 'username');
    final password = await _requiredSecret(_passwordAccount, 'password');
    final uri = _apiBaseUri.resolve('login');
    final response = await _send(
      'POST',
      uri,
      headers: {
        'Api-Key': apiKey,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'username': username, 'password': password}),
    );
    final decoded = _decodeJson(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(_errorMessage(decoded, response.statusCode),
          uri: uri);
    }
    final token = decoded['token'];
    if (token is! String || token.isEmpty) {
      throw const FormatException(
          'OpenSubtitles did not return a session token.');
    }
    _accessToken = token;
    return token;
  }

  Future<String> _requiredSecret(String account, String label) async {
    final value = await _secrets.read(account);
    if (value == null || value.isEmpty) {
      throw StateError('Configure the OpenSubtitles $label before continuing.');
    }
    return value;
  }

  Future<OpenSubtitleHttpResponse> _send(
    String method,
    Uri uri, {
    Map<String, String> headers = const {},
    String? body,
    bool followHttpsRedirects = false,
  }) async {
    if (uri.scheme != 'https') {
      throw const FormatException('Subtitle provider requests must use HTTPS.');
    }
    final requestHandler = _requestHandler;
    if (requestHandler != null) {
      return requestHandler(method, uri, headers, body);
    }
    final client = _clientFactory();
    try {
      client.connectionTimeout = const Duration(seconds: 15);
      var requestUri = uri;
      for (var redirectCount = 0; redirectCount <= 3; redirectCount++) {
        final request = await client.openUrl(method, requestUri);
        request.followRedirects = false;
        request.headers.set(HttpHeaders.userAgentHeader, _userAgent);
        headers.forEach((name, value) => request.headers.set(name, value));
        if (body != null) request.write(body);
        final response =
            await request.close().timeout(const Duration(seconds: 30));
        if (response.statusCode >= 300 && response.statusCode < 400) {
          final location = response.headers.value(HttpHeaders.locationHeader);
          if (!followHttpsRedirects ||
              method != 'GET' ||
              location == null ||
              redirectCount == 3) {
            throw HttpException(
              'OpenSubtitles redirected the request; refusing an unexpected redirect.',
              uri: requestUri,
            );
          }
          final nextUri = requestUri.resolve(location);
          if (nextUri.scheme != 'https' || nextUri.host.isEmpty) {
            throw const FormatException(
              'Subtitle download redirected to a non-HTTPS URL.',
            );
          }
          requestUri = nextUri;
          continue;
        }
        final bytes = BytesBuilder(copy: false);
        await for (final chunk
            in response.timeout(const Duration(seconds: 30))) {
          if (bytes.length + chunk.length > _maxResponseBytes) {
            throw const FormatException(
              'Subtitle response exceeds the size limit.',
            );
          }
          bytes.add(chunk);
        }
        final data = bytes.takeBytes();
        return OpenSubtitleHttpResponse(
          response.statusCode,
          data,
          utf8.decode(data, allowMalformed: true),
        );
      }
      throw HttpException('Too many subtitle download redirects.', uri: uri);
    } finally {
      client.close(force: true);
    }
  }

  Map<String, dynamic> _decodeJson(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map) {
      throw const FormatException('OpenSubtitles returned invalid JSON.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  String _errorMessage(Map<String, dynamic> response, int statusCode) {
    final message = response['message'];
    if (message is String && message.trim().isNotEmpty) {
      return 'OpenSubtitles: ${message.trim()} (HTTP $statusCode).';
    }
    return 'OpenSubtitles request failed with HTTP $statusCode.';
  }
}

class DownloadedSubtitle {
  const DownloadedSubtitle({required this.fileName, required this.content});

  final String fileName;
  final String content;
}

class OpenSubtitleHttpResponse {
  const OpenSubtitleHttpResponse(this.statusCode, this.bytes, this.body);

  factory OpenSubtitleHttpResponse.json(
    int statusCode,
    Map<String, dynamic> json,
  ) {
    final body = jsonEncode(json);
    final bytes = utf8.encode(body);
    return OpenSubtitleHttpResponse(statusCode, bytes, body);
  }

  final int statusCode;
  final List<int> bytes;
  final String body;
}
