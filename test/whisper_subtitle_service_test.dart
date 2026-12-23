import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/core/whisper_subtitle_service.dart';

void main() {
  group('WhisperSubtitleService', () {
    late Directory directory;
    late File media;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('whisper-test-');
      media = File('${directory.path}/media.mp4');
      await media.writeAsBytes([0]);
    });

    tearDown(() async {
      await directory.delete(recursive: true);
    });

    test('offers the requested full-size and turbo model variants', () {
      expect(
        WhisperModel.supported.map((model) => model.id),
        [
          'tiny',
          'base',
          'small',
          'medium',
          'large-v1',
          'large-v2',
          'large-v3',
          'large-v3-turbo',
        ],
      );
      expect(
        WhisperModel.supported
            .singleWhere((model) => model.id == 'large-v3')
            .displayName,
        'large / large-v3',
      );
    });

    test('rejects unsupported languages before downloading a model', () async {
      final service = WhisperSubtitleService(dataDirectory: directory.path);

      await expectLater(
        service.generateSubtitle(
          mediaPath: media.path,
          modelId: 'tiny',
          language: 'xx',
        ),
        throwsArgumentError,
      );
    });

    test('rejects unknown model identifiers before downloading', () async {
      final service = WhisperSubtitleService(dataDirectory: directory.path);

      await expectLater(
        service.generateSubtitle(
          mediaPath: media.path,
          modelId: 'unknown',
          language: 'auto',
        ),
        throwsArgumentError,
      );
    });
  });
}
