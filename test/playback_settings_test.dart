import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/settings/models/settings.dart';
import 'package:rein_player/utils/constants/rp_enums.dart';

void main() {
  test('new Playback preferences default safely for older settings', () {
    final restored = Settings.fromJson(const {});

    expect(restored.repeatPlaybackMode, RepeatPlaybackMode.disabled);
    expect(restored.shufflePlaybackMode, isFalse);
    expect(restored.playbackSpeedStep, 0.1);
    expect(restored.playbackSpeed, 1);
    expect(restored.keepPlaybackSpeedChanges, isTrue);
    expect(restored.hideCursorInFullscreen, isTrue);
  });

  test('Playback preferences survive settings serialization', () {
    final restored = Settings.fromJson(
      Settings(
        repeatPlaybackMode: RepeatPlaybackMode.repeatPlaylist,
        shufflePlaybackMode: true,
        playbackSpeedStep: 0.25,
        playbackSpeed: 1.5,
        keepPlaybackSpeedChanges: false,
        showThumbnailPreviewOnNavBar: false,
        showTimeInfoOnTooltip: false,
        showBookmarkMarkers: false,
        pauseWhenSeekingWithMouse: true,
        hideCursorInFullscreen: false,
      ).toJson(),
    );

    expect(restored.repeatPlaybackMode, RepeatPlaybackMode.repeatPlaylist);
    expect(restored.shufflePlaybackMode, isTrue);
    expect(restored.playbackSpeedStep, 0.25);
    expect(restored.playbackSpeed, 1.5);
    expect(restored.keepPlaybackSpeedChanges, isFalse);
    expect(restored.showThumbnailPreviewOnNavBar, isFalse);
    expect(restored.showTimeInfoOnTooltip, isFalse);
    expect(restored.showBookmarkMarkers, isFalse);
    expect(restored.pauseWhenSeekingWithMouse, isTrue);
    expect(restored.hideCursorInFullscreen, isFalse);
  });
}
