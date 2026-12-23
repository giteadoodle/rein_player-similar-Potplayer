import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/video/stereo3d_service.dart';

void main() {
  test('SBS half left/right converts to MPV stereo3d filter', () {
    const profile = Stereo3DProfile(
      input: StereoInputFormat.sbsHalfLeftRight,
      output: StereoOutputFormat.sbsFull,
    );
    expect(profile.inputFilterName, 'sbs2l');
    expect(profile.outputFilterName, 'sbsl');
    expect(
      profile.mpvFilter,
      'lavfi=[stereo3d=sbs2l:sbsl]',
    );
  });

  test('swap eyes changes SBS and TAB input mappings', () {
    const sbs = Stereo3DProfile(
      input: StereoInputFormat.sbsHalfLeftRight,
      output: StereoOutputFormat.sbsFull,
      swapEyes: true,
    );
    const tab = Stereo3DProfile(
      input: StereoInputFormat.tabLeftRight,
      output: StereoOutputFormat.tabFull,
      swapEyes: true,
    );

    expect(sbs.effectiveInputFilterName, 'sbs2r');
    expect(tab.effectiveInputFilterName, 'tbr');
  });

  test('anaglyph and mono output formats are represented', () {
    const redCyan = Stereo3DProfile(
      input: StereoInputFormat.sbsLeftRight,
      output: StereoOutputFormat.anaglyphRedCyan,
    );
    const monoRight = Stereo3DProfile(
      input: StereoInputFormat.sbsLeftRight,
      output: StereoOutputFormat.monoRight,
    );

    expect(redCyan.outputFilterName, 'arcc');
    expect(monoRight.outputFilterName, 'mr');
  });
}
