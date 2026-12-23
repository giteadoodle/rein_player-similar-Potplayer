import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/utils/helpers/playback_time_parser.dart';

void main() {
  group('PlaybackTimeParser', () {
    test('parses seconds and minute-second input', () {
      expect(PlaybackTimeParser.parse('90.5'),
          const Duration(milliseconds: 90500));
      expect(PlaybackTimeParser.parse('02:03'),
          const Duration(minutes: 2, seconds: 3));
    });

    test('parses hours and millisecond precision', () {
      expect(
        PlaybackTimeParser.parse('1:02:03.125'),
        const Duration(hours: 1, minutes: 2, seconds: 3, milliseconds: 125),
      );
    });

    test('rejects malformed and out-of-range clock input', () {
      expect(PlaybackTimeParser.parse(''), isNull);
      expect(PlaybackTimeParser.parse('1:60:00'), isNull);
      expect(PlaybackTimeParser.parse('1:02:60'), isNull);
      expect(PlaybackTimeParser.parse('1:2:3:4'), isNull);
      expect(PlaybackTimeParser.parse('-1'), isNull);
    });
  });
}
