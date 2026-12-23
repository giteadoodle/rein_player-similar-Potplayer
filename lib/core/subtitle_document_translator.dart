typedef TranslateSubtitleTexts = Future<List<String>> Function(
  String sourceLanguage,
  String targetLanguage,
  List<String> texts,
);

enum SubtitleTranslationDisplay {
  translationOnly,
  originalThenTranslation,
  translationThenOriginal,
}

class SubtitleDocumentTranslator {
  SubtitleDocumentTranslator(this._translateTexts);

  final TranslateSubtitleTexts _translateTexts;

  Future<String> translate(
    String subtitle, {
    required String sourceLanguage,
    required String targetLanguage,
    required SubtitleTranslationDisplay display,
  }) async {
    if (sourceLanguage == targetLanguage) {
      throw const FormatException('Choose two different subtitle languages.');
    }
    final blocks = subtitle
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split(RegExp(r'\n[ \t]*\n'));
    final parsed = <_SubtitleBlock>[];
    final texts = <String>[];
    for (final block in blocks) {
      final lines = block.split('\n');
      final timeIndex = lines.indexWhere(_isTimeLine);
      if (timeIndex < 0 || timeIndex + 1 >= lines.length) {
        parsed.add(_SubtitleBlock.raw(block));
        continue;
      }
      final cueLines = lines.skip(timeIndex + 1).toList();
      final translatedLines = <_TranslatedLine>[];
      for (final line in cueLines) {
        final translatedLine = _TranslatedLine.parse(line);
        translatedLines.add(translatedLine);
        texts.addAll(translatedLine.translatableParts);
      }
      parsed.add(
        _SubtitleBlock.cue(
          lines.take(timeIndex + 1).toList(),
          cueLines,
          translatedLines,
        ),
      );
    }
    if (!parsed.any((block) => block.isCue)) {
      throw const FormatException(
        'Translation currently supports timed SRT and WebVTT subtitle files.',
      );
    }
    final translatedTexts = texts.isEmpty
        ? const <String>[]
        : await _translateTexts(sourceLanguage, targetLanguage, texts);
    if (translatedTexts.length != texts.length) {
      throw StateError('The translation engine returned an incomplete result.');
    }
    var translationIndex = 0;
    final output = <String>[];
    for (final block in parsed) {
      if (!block.isCue) {
        output.add(block.rawText);
        continue;
      }
      final translatedLines = block.translatedLines!.map((line) {
        final translatedParts = <String>[];
        for (var index = 0; index < line.translatableParts.length; index++) {
          translatedParts.add(translatedTexts[translationIndex++]);
        }
        return line.rebuild(translatedParts);
      }).toList();
      final displayedLines = switch (display) {
        SubtitleTranslationDisplay.translationOnly => translatedLines,
        SubtitleTranslationDisplay.originalThenTranslation => [
            ...block.sourceLines!,
            ...translatedLines,
          ],
        SubtitleTranslationDisplay.translationThenOriginal => [
            ...translatedLines,
            ...block.sourceLines!,
          ],
      };
      output.add([...block.headerLines!, ...displayedLines].join('\n'));
    }
    return output.join('\n\n');
  }

  static bool _isTimeLine(String line) => RegExp(
        r'^\s*(?:\d{2}:)?\d{2}:\d{2}[,.]\d{3}\s+-->\s+'
        r'(?:\d{2}:)?\d{2}:\d{2}[,.]\d{3}',
      ).hasMatch(line);
}

class _SubtitleBlock {
  const _SubtitleBlock.raw(this.rawText)
      : isCue = false,
        headerLines = null,
        sourceLines = null,
        translatedLines = null;

  const _SubtitleBlock.cue(
    this.headerLines,
    this.sourceLines,
    this.translatedLines,
  )   : isCue = true,
        rawText = '';

  final bool isCue;
  final String rawText;
  final List<String>? headerLines;
  final List<String>? sourceLines;
  final List<_TranslatedLine>? translatedLines;
}

class _TranslatedLine {
  _TranslatedLine(this._segments);

  final List<_LineSegment> _segments;

  List<String> get translatableParts => [
        for (final segment in _segments)
          if (segment.text != null) segment.text!,
      ];

  factory _TranslatedLine.parse(String line) {
    final segments = <_LineSegment>[];
    final markup = RegExp(r'<[^>]*>|\{\\[^}]*\}|\\[Nn]');
    var previous = 0;
    for (final match in markup.allMatches(line)) {
      if (match.start > previous) {
        segments.add(_LineSegment.plain(line.substring(previous, match.start)));
      }
      segments.add(_LineSegment.literal(match.group(0)!));
      previous = match.end;
    }
    if (previous < line.length) {
      segments.add(_LineSegment.plain(line.substring(previous)));
    }
    if (segments.isEmpty) segments.add(_LineSegment.plain(line));
    return _TranslatedLine(segments);
  }

  String rebuild(List<String> translatedParts) {
    final output = StringBuffer();
    var index = 0;
    for (final segment in _segments) {
      if (segment.text != null) {
        output.write(translatedParts[index++]);
      } else {
        output.write(segment.literal);
      }
    }
    return output.toString();
  }
}

class _LineSegment {
  const _LineSegment.plain(this.text) : literal = null;
  const _LineSegment.literal(this.literal) : text = null;

  final String? text;
  final String? literal;
}
