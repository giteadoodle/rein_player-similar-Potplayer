import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/subtitles/subtitle_translation_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('empty subtitle text is not sent to a provider', () async {
    final result = await SubtitleTranslationService().translate(
      '  ',
      const SubtitleTranslationConfig(),
    );

    expect(result, '');
  });

  test('generic large model mapping is not needed for translation config', () {
    const config = SubtitleTranslationConfig(
      provider: SubtitleTranslationProvider.libreTranslate,
      targetLanguage: 'id',
    );

    expect(config.provider, SubtitleTranslationProvider.libreTranslate);
    expect(config.targetLanguage, 'id');
  });
}
