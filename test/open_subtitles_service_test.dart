import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/core/open_subtitles_service.dart';
import 'package:rein_player/core/subtitle_secret_store.dart';

void main() {
  group('OpenSubtitlesService', () {
    late _MemorySubtitleSecrets secrets;

    setUp(() {
      secrets = _MemorySubtitleSecrets()
        ..values['opensubtitles-api-key'] = 'api-key'
        ..values['opensubtitles-username'] = 'user'
        ..values['opensubtitles-password'] = 'password';
    });

    test('search sends an encoded title and maps downloadable files', () async {
      final requests = <_RecordedRequest>[];
      final service = OpenSubtitlesService(
        secrets: secrets,
        requestHandler: (method, uri, headers, body) async {
          requests.add(_RecordedRequest(method, uri, headers, body));
          return OpenSubtitleHttpResponse.json(200, {
            'data': [
              {
                'attributes': {
                  'language': 'en',
                  'release': 'Example.Release',
                  'download_count': 23,
                  'files': [
                    {'file_id': 42, 'file_name': 'example.srt'}
                  ],
                },
              },
            ],
          });
        },
      );

      final results = await service.search(
        query: '  Example Movie  ',
        language: 'en',
      );

      expect(requests, hasLength(1));
      expect(requests.single.method, 'GET');
      expect(requests.single.uri.queryParameters, {
        'query': 'example movie',
        'languages': 'en',
      });
      expect(requests.single.headers['Api-Key'], 'api-key');
      expect(results.single.fileId, 42);
      expect(results.single.fileName, 'example.srt');
      expect(results.single.downloadCount, 23);
    });

    test('login and download use credentials only on provider API requests',
        () async {
      final requests = <_RecordedRequest>[];
      final service = OpenSubtitlesService(
        secrets: secrets,
        requestHandler: (method, uri, headers, body) async {
          requests.add(_RecordedRequest(method, uri, headers, body));
          if (uri.path.endsWith('/login')) {
            return OpenSubtitleHttpResponse.json(200, {'token': 'session'});
          }
          if (uri.path.endsWith('/download')) {
            return OpenSubtitleHttpResponse.json(200, {
              'link': 'https://cdn.example.test/subtitle.srt',
              'file_name': 'subtitle.srt',
            });
          }
          return OpenSubtitleHttpResponse(
            200,
            utf8.encode('1\n00:00:01,000 --> 00:00:02,000\nHello\n'),
            '1\n00:00:01,000 --> 00:00:02,000\nHello\n',
          );
        },
      );

      final subtitle = await service.download(
        const OpenSubtitleResult(
          fileId: 7,
          fileName: 'subtitle.srt',
          language: 'en',
          release: 'Example',
          downloadCount: 2,
        ),
      );

      expect(requests.map((request) => request.uri.path), [
        '/api/v1/login',
        '/api/v1/download',
        '/subtitle.srt',
      ]);
      expect(jsonDecode(requests[0].body!)['password'], 'password');
      expect(requests[1].headers['Authorization'], 'Bearer session');
      expect(requests[1].headers['Api-Key'], 'api-key');
      expect(requests[2].headers.containsKey('Api-Key'), isFalse);
      expect(subtitle.fileName, 'subtitle.srt');
      expect(subtitle.content, contains('Hello'));
    });

    test('rejects non-HTTPS URLs returned for subtitle downloads', () async {
      final service = OpenSubtitlesService(
        secrets: secrets,
        requestHandler: (method, uri, headers, body) async {
          if (uri.path.endsWith('/login')) {
            return OpenSubtitleHttpResponse.json(200, {'token': 'session'});
          }
          return OpenSubtitleHttpResponse.json(200, {
            'link': 'http://cdn.example.test/subtitle.srt',
            'file_name': 'subtitle.srt',
          });
        },
      );

      await expectLater(
        service.download(
          const OpenSubtitleResult(
            fileId: 7,
            fileName: 'subtitle.srt',
            language: 'en',
            release: '',
            downloadCount: 0,
          ),
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('requires credentials and rejects malformed search responses',
        () async {
      final service = OpenSubtitlesService(
        secrets: _MemorySubtitleSecrets(),
        requestHandler: (method, uri, headers, body) async =>
            OpenSubtitleHttpResponse.json(200, const {}),
      );

      await expectLater(
        service.search(query: 'movie', language: 'en'),
        throwsA(isA<StateError>()),
      );
    });
  });
}

class _MemorySubtitleSecrets implements SubtitleCredentialsStore {
  final values = <String, String>{};

  @override
  Future<void> delete(String name) async {
    values.remove(name);
  }

  @override
  Future<String?> read(String name) async => values[name];

  @override
  Future<void> store(String name, String value) async {
    values[name] = value;
  }
}

class _RecordedRequest {
  const _RecordedRequest(this.method, this.uri, this.headers, this.body);

  final String method;
  final Uri uri;
  final Map<String, String> headers;
  final String? body;
}
