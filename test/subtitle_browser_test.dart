import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/subtitles/subtitle_cue.dart';

void main() {
  test('SRT parser reads timing and cue text', () {
    const content = '1\n00:00:01,500 --> 00:00:03,250\nHello\n\n'
        '2\n00:00:04,000 --> 00:00:05,000\nWorld';

    final cues = SubtitleCueParser.parse(content);

    expect(cues, hasLength(2));
    expect(cues.first.start, const Duration(seconds: 1, milliseconds: 500));
    expect(cues.first.end, const Duration(seconds: 3, milliseconds: 250));
    expect(cues.first.text, 'Hello');
  });

  test('Subtitle cue shift changes both timestamps', () {
    const content = '1\n00:00:01,000 --> 00:00:02,000\nTest';
    final shifted = SubtitleCueParser.shift(
      SubtitleCueParser.parse(content),
      const Duration(milliseconds: 500),
    );

    expect(
      SubtitleCueParser.formatTimestamp(shifted.first.start),
      '00:00:01,500',
    );
    expect(
      SubtitleCueParser.formatTimestamp(shifted.first.end),
      '00:00:02,500',
    );
  });

  test('negative cue shift clamps at zero', () {
    const content = '1\n00:00:00,200 --> 00:00:01,000\nTest';
    final shifted = SubtitleCueParser.shift(
      SubtitleCueParser.parse(content),
      const Duration(milliseconds: -500),
    );

    expect(shifted.first.start, Duration.zero);
  });

  test('parser serializes editable cues to SRT', () {
    final cue = SubtitleCue(
      index: 1,
      start: const Duration(seconds: 1),
      end: const Duration(seconds: 2),
      text: 'Edited',
    );

    expect(
      SubtitleCueParser.toSrt([cue]),
      '1\n00:00:01,000 --> 00:00:02,000\nEdited\n\n',
    );
  });
}
