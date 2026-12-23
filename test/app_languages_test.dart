import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/localization/app_languages.dart';
import 'package:rein_player/utils/localization/app_translations.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

void main() {
  test('only English and Indonesian are supported app languages', () {
    expect(
      AppLanguage.values.map((language) => language.code),
      ['en', 'id'],
    );
    expect(AppLanguage.fromCode('de'), AppLanguage.english);
    expect(
      AppLanguage.fromDeviceLocale(const Locale('id', 'ID')),
      AppLanguage.indonesian,
    );
    expect(
      AppLanguage.fromDeviceLocale(const Locale('fr', 'FR')),
      AppLanguage.english,
    );
    expect(AppTranslations().keys.keys, {'en', 'id'});
    expect(
      AppTranslations().keys['id']![LocaleKeys.menuSubtitles],
      'Subtitle',
    );
  });
}
