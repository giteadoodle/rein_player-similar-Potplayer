class PlaybackTimeParser {
  PlaybackTimeParser._();

  static Duration? parse(String input) {
    final value = input.trim();
    if (value.isEmpty) return null;

    final parts = value.split(':');
    if (parts.length > 3) return null;

    final secondsText = parts.last;
    final seconds = double.tryParse(secondsText);
    if (seconds == null || !seconds.isFinite || seconds < 0) return null;

    int hours = 0;
    int minutes = 0;
    if (parts.length == 2) {
      minutes = int.tryParse(parts[0]) ?? -1;
    } else if (parts.length == 3) {
      hours = int.tryParse(parts[0]) ?? -1;
      minutes = int.tryParse(parts[1]) ?? -1;
    }

    if (hours < 0 ||
        minutes < 0 ||
        (parts.length == 3 && minutes > 59) ||
        (parts.length > 1 && seconds >= 60)) {
      return null;
    }

    final totalMilliseconds =
        ((hours * 3600 + minutes * 60 + seconds) * 1000).round();
    return Duration(milliseconds: totalMilliseconds);
  }
}
