import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/models/subtitle_settings.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';

void main() {
  group('SubtitleSettings', () {
    test('keeps zero delay for settings saved before delay was introduced', () {
      final settings = SubtitleSettings.fromJson({
        RpKeysConstants.subtitleFontSizeKey: 20,
      });

      expect(settings.delaySeconds, 0);
    });

    test('round-trips subtitle delay with the rest of the style settings', () {
      final settings = SubtitleSettings(
        fontFamily: 'Noto Sans',
        fontSize: 24,
        textAlign: TextAlign.right,
        delaySeconds: -2.5,
      );

      final restored = SubtitleSettings.fromJson(settings.toJson());

      expect(restored.fontFamily, 'Noto Sans');
      expect(restored.fontSize, 24);
      expect(restored.textAlign, TextAlign.right);
      expect(restored.delaySeconds, -2.5);
    });

    test('clamps persisted delay and invalid alignment values', () {
      final settings = SubtitleSettings.fromJson({
        RpKeysConstants.subtitleDelaySecondsKey: 900,
        RpKeysConstants.subtitleTextAlignKey: 99,
      });

      expect(settings.delaySeconds, 600);
      expect(settings.textAlign, TextAlign.values.last);
    });
  });
}
