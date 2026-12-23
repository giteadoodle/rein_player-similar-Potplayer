import 'package:get/get.dart';

import 'translations/en.dart';
import 'translations/id.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en': EnTranslations.translations,
        'id': IdTranslations.translations,
      };
}
