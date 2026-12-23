import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/core/subtitle_document_translator.dart';

void main() {
  group('SubtitleDocumentTranslator', () {
    test('preserves cue timings and inline markup in translation-only mode',
        () async {
      final translator = SubtitleDocumentTranslator(
        (source, target, texts) async => [
          for (final text in texts) text.toUpperCase(),
        ],
      );

      final output = await translator.translate(
        '1\n00:00:01,000 --> 00:00:02,500\n<i>Hello</i>\n\n'
        '2\n00:00:03,000 --> 00:00:04,000\nGoodbye',
        sourceLanguage: 'en',
        targetLanguage: 'id',
        display: SubtitleTranslationDisplay.translationOnly,
      );

      expect(
        output,
        '1\n00:00:01,000 --> 00:00:02,500\n<i>HELLO</i>\n\n'
        '2\n00:00:03,000 --> 00:00:04,000\nGOODBYE',
      );
    });

    test('can display source and translated text without changing timings',
        () async {
      final translator = SubtitleDocumentTranslator(
        (source, target, texts) async => ['Terima kasih'],
      );

      final output = await translator.translate(
        '00:00:01.000 --> 00:00:02.000\nThank you',
        sourceLanguage: 'en',
        targetLanguage: 'id',
        display: SubtitleTranslationDisplay.translationThenOriginal,
      );

      expect(
        output,
        '00:00:01.000 --> 00:00:02.000\nTerima kasih\nThank you',
      );
    });

    test('rejects unsupported subtitle formats instead of corrupting them',
        () async {
      final translator = SubtitleDocumentTranslator(
        (source, target, texts) async => texts,
      );

      await expectLater(
        translator.translate(
          '[Events]\nDialogue: 0,0:00:01.00,0:00:02.00,Default,,0,0,0,,Hello',
          sourceLanguage: 'en',
          targetLanguage: 'id',
          display: SubtitleTranslationDisplay.translationOnly,
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
