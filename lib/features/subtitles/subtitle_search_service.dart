import 'package:url_launcher/url_launcher.dart';

enum SubtitleSearchProvider {
  openSubtitles,
  napisy24,
  podnapisi,
  subdl,
  titlovi,
  ysub,
}

class SubtitleSearchService {
  static Uri searchUri(
    SubtitleSearchProvider provider,
    String title,
  ) {
    final encoded = Uri.encodeQueryComponent(title.trim());
    switch (provider) {
      case SubtitleSearchProvider.openSubtitles:
        return Uri.parse(
          'https://www.opensubtitles.com/en/search-all/q-$encoded',
        );
      case SubtitleSearchProvider.napisy24:
        return Uri.parse(
          'https://www.napisy24.pl/search?str=$encoded',
        );
      case SubtitleSearchProvider.podnapisi:
        return Uri.parse(
          'https://www.podnapisi.net/subtitles/search/advanced?keywords=$encoded',
        );
      case SubtitleSearchProvider.subdl:
        return Uri.parse(
          'https://subdl.com/search/$encoded',
        );
      case SubtitleSearchProvider.titlovi:
        return Uri.parse(
          'https://titlovi.com/prevodi/?search=$encoded',
        );
      case SubtitleSearchProvider.ysub:
        return Uri.parse(
          'https://ysubs.com/search?query=$encoded',
        );
    }
  }

  Future<bool> openSearch(
    SubtitleSearchProvider provider,
    String title,
  ) {
    return launchUrl(
      searchUri(provider, title),
      mode: LaunchMode.externalApplication,
    );
  }
}
