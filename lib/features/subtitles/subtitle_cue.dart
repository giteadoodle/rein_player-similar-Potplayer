class SubtitleCue {
  int index;
  Duration start;
  Duration end;
  String text;

  SubtitleCue({
    required this.index,
    required this.start,
    required this.end,
    required this.text,
  });

  SubtitleCue copyWith({
    int? index,
    Duration? start,
    Duration? end,
    String? text,
  }) {
    return SubtitleCue(
      index: index ?? this.index,
      start: start ?? this.start,
      end: end ?? this.end,
      text: text ?? this.text,
    );
  }
}

class SubtitleCueParser {
  static List<SubtitleCue> parse(String content) {
    final cues = <SubtitleCue>[];
    final normalized = content.replaceAll('\r\n', '\n');
    final assMatch = RegExp(
      r'^Dialogue:\s*(.+)$',
      multiLine: true,
    );
    if (assMatch.hasMatch(normalized)) {
      return _parseAss(normalized);
    }

    final blocks = normalized.split(RegExp(r'\n\s*\n'));
    for (final block in blocks) {
      final lines =
          block.split('\n').where((line) => line.trim().isNotEmpty).toList();
      if (lines.isEmpty) continue;

      var timingIndex = lines.indexWhere((line) => line.contains('-->'));
      if (timingIndex < 0) continue;

      final timing = lines[timingIndex]
          .split('-->')
          .map((part) => part.trim().split(RegExp(r'\s+')).first)
          .toList();
      if (timing.length != 2) continue;
      final start = _parseTimestamp(timing[0]);
      final end = _parseTimestamp(timing[1]);
      if (start == null || end == null) continue;

      var index = cues.length + 1;
      if (timingIndex > 0) {
        index = int.tryParse(lines.first.trim()) ?? index;
      }
      final text = lines
          .skip(timingIndex + 1)
          .join('\n')
          .replaceAll(RegExp(r'<[^>]+>'), '');
      cues.add(
        SubtitleCue(
          index: index,
          start: start,
          end: end,
          text: text,
        ),
      );
    }
    return cues;
  }

  static List<SubtitleCue> _parseAss(String content) {
    final cues = <SubtitleCue>[];
    for (final line in content.split('\n')) {
      if (!line.startsWith('Dialogue:')) continue;
      final fields = line.substring('Dialogue:'.length).split(',');
      if (fields.length < 10) continue;
      final start = _parseTimestamp(fields[1].trim());
      final end = _parseTimestamp(fields[2].trim());
      if (start == null || end == null) continue;
      final text = fields
          .skip(9)
          .join(',')
          .replaceAll(RegExp(r'\{[^}]*\}'), '')
          .replaceAll(r'\N', '\n')
          .replaceAll(r'\n', '\n');
      cues.add(
        SubtitleCue(
          index: cues.length + 1,
          start: start,
          end: end,
          text: text,
        ),
      );
    }
    return cues;
  }

  static Duration? _parseTimestamp(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    final parts = normalized.split(':');
    if (parts.length == 3) {
      final hours = int.tryParse(parts[0]);
      final minutes = int.tryParse(parts[1]);
      final seconds = double.tryParse(parts[2]);
      if (hours == null || minutes == null || seconds == null) return null;
      final micros =
          ((hours * 3600 + minutes * 60 + seconds) * 1000000).round();
      return Duration(microseconds: micros);
    }
    if (parts.length == 2) {
      final minutes = int.tryParse(parts[0]);
      final seconds = double.tryParse(parts[1]);
      if (minutes == null || seconds == null) return null;
      return Duration(
        microseconds: ((minutes * 60 + seconds) * 1000000).round(),
      );
    }
    return null;
  }

  static String formatTimestamp(Duration duration, {bool comma = true}) {
    var micros = duration.inMicroseconds;
    if (micros < 0) micros = 0;
    final hours = micros ~/ 3600000000;
    micros %= 3600000000;
    final minutes = micros ~/ 60000000;
    micros %= 60000000;
    final seconds = micros ~/ 1000000;
    final milliseconds = (micros % 1000000) ~/ 1000;
    final separator = comma ? ',' : '.';
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}'
        '$separator${milliseconds.toString().padLeft(3, '0')}';
  }

  static String toSrt(List<SubtitleCue> cues) {
    final buffer = StringBuffer();
    for (var i = 0; i < cues.length; i++) {
      final cue = cues[i];
      buffer.writeln(i + 1);
      buffer.writeln(
        '${formatTimestamp(cue.start)} --> ${formatTimestamp(cue.end)}',
      );
      buffer.writeln(cue.text);
      buffer.writeln();
    }
    return buffer.toString();
  }

  static List<SubtitleCue> shift(
    List<SubtitleCue> cues,
    Duration offset,
  ) {
    return cues.map((cue) {
      var start = cue.start + offset;
      var end = cue.end + offset;
      if (start.isNegative) start = Duration.zero;
      if (end.isNegative) end = Duration.zero;
      if (end < start) end = start;
      return cue.copyWith(start: start, end: end);
    }).toList();
  }
}
