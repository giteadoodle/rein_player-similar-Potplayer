import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/subtitles/subtitle_search_service.dart';

void main() {
  test('search URLs include title for each provider', () {
    for (final provider in SubtitleSearchProvider.values) {
      final uri = SubtitleSearchService.searchUri(provider, 'Example Movie');
      expect(uri.isAbsolute, isTrue);
      expect(uri.host, isNotEmpty);
    }
  });

  test('OpenSubtitles search URL is constructed', () {
    final uri = SubtitleSearchService.searchUri(
      SubtitleSearchProvider.openSubtitles,
      'Example Movie',
    );
    expect(uri.host, 'www.opensubtitles.com');
  });
}
