import 'dart:io';

enum StereoInputFormat {
  sbsLeftRight,
  sbsRightLeft,
  sbsHalfLeftRight,
  sbsHalfRightLeft,
  tabLeftRight,
  tabRightLeft,
  tabHalfLeftRight,
  tabHalfRightLeft,
  interleavedRowsLeftRight,
  interleavedColumnsLeftRight,
  alternatingLeftRight,
  framePack,
  checkerboardLeftRight,
}

enum StereoOutputFormat {
  monoLeft,
  monoRight,
  sbsFull,
  sbsHalf,
  tabFull,
  tabHalf,
  anaglyphRedCyan,
  anaglyphRedBlueGray,
  anaglyphGreenMagenta,
  anaglyphYellowBlue,
  interleavedRows,
  interleavedColumns,
  checkerboard,
  hdmiFramePack,
}

class Stereo3DProfile {
  final StereoInputFormat input;
  final StereoOutputFormat output;
  final bool swapEyes;
  final bool preserveResolution;

  const Stereo3DProfile({
    this.input = StereoInputFormat.sbsHalfLeftRight,
    this.output = StereoOutputFormat.sbsFull,
    this.swapEyes = false,
    this.preserveResolution = true,
  });

  String get inputFilterName {
    switch (input) {
      case StereoInputFormat.sbsLeftRight:
        return 'sbsl';
      case StereoInputFormat.sbsRightLeft:
        return 'sbsr';
      case StereoInputFormat.sbsHalfLeftRight:
        return 'sbs2l';
      case StereoInputFormat.sbsHalfRightLeft:
        return 'sbs2r';
      case StereoInputFormat.tabLeftRight:
        return 'tbl';
      case StereoInputFormat.tabRightLeft:
        return 'tbr';
      case StereoInputFormat.tabHalfLeftRight:
        return 'tb2l';
      case StereoInputFormat.tabHalfRightLeft:
        return 'tb2r';
      case StereoInputFormat.interleavedRowsLeftRight:
        return 'irl';
      case StereoInputFormat.interleavedColumnsLeftRight:
        return 'icl';
      case StereoInputFormat.alternatingLeftRight:
        return 'al';
      case StereoInputFormat.framePack:
        return 'hdmi';
      case StereoInputFormat.checkerboardLeftRight:
        return 'chl';
    }
  }

  String get effectiveInputFilterName {
    if (!swapEyes) return inputFilterName;
    switch (input) {
      case StereoInputFormat.sbsLeftRight:
        return 'sbsr';
      case StereoInputFormat.sbsRightLeft:
        return 'sbsl';
      case StereoInputFormat.sbsHalfLeftRight:
        return 'sbs2r';
      case StereoInputFormat.sbsHalfRightLeft:
        return 'sbs2l';
      case StereoInputFormat.tabLeftRight:
        return 'tbr';
      case StereoInputFormat.tabRightLeft:
        return 'tbl';
      case StereoInputFormat.tabHalfLeftRight:
        return 'tb2r';
      case StereoInputFormat.tabHalfRightLeft:
        return 'tb2l';
      case StereoInputFormat.interleavedRowsLeftRight:
        return 'irr';
      case StereoInputFormat.interleavedColumnsLeftRight:
        return 'icr';
      case StereoInputFormat.alternatingLeftRight:
        return 'ar';
      case StereoInputFormat.framePack:
        return 'hdmi';
      case StereoInputFormat.checkerboardLeftRight:
        return 'chr';
    }
  }

  String get outputFilterName {
    switch (output) {
      case StereoOutputFormat.monoLeft:
        return 'ml';
      case StereoOutputFormat.monoRight:
        return 'mr';
      case StereoOutputFormat.sbsFull:
        return 'sbsl';
      case StereoOutputFormat.sbsHalf:
        return 'sbs2l';
      case StereoOutputFormat.tabFull:
        return 'tbl';
      case StereoOutputFormat.tabHalf:
        return 'tb2l';
      case StereoOutputFormat.anaglyphRedCyan:
        return 'arcc';
      case StereoOutputFormat.anaglyphRedBlueGray:
        return 'arbg';
      case StereoOutputFormat.anaglyphGreenMagenta:
        return 'agmc';
      case StereoOutputFormat.anaglyphYellowBlue:
        return 'aybc';
      case StereoOutputFormat.interleavedRows:
        return 'irl';
      case StereoOutputFormat.interleavedColumns:
        return 'icl';
      case StereoOutputFormat.checkerboard:
        return 'chl';
      case StereoOutputFormat.hdmiFramePack:
        return 'hdmi';
    }
  }

  String get ffmpegFilter =>
      'stereo3d=$effectiveInputFilterName:$outputFilterName';

  String get mpvFilter =>
      'lavfi=[stereo3d=$effectiveInputFilterName:$outputFilterName]';

  Future<String?> inspectMvc(String mediaLocation) async {
    final result = await Process.run('ffprobe', [
      '-v',
      'error',
      '-select_streams',
      'v:0',
      '-show_entries',
      'stream=codec_name,codec_long_name,profile,codec_type',
      '-of',
      'json',
      mediaLocation,
    ]);
    if (result.exitCode != 0) return null;
    final output = result.stdout.toString().toLowerCase();
    if (output.contains('mvc') ||
        output.contains('multiview') ||
        output.contains('stereo') ||
        output.contains('3d')) {
      return 'MVC/multiview metadata detected';
    }
    return null;
  }

  Future<String> detectDecoderSupport() async {
    final ffmpeg = await Process.run(
      'ffmpeg',
      ['-hide_banner', '-decoders'],
    );
    if (ffmpeg.exitCode != 0) {
      return 'FFmpeg unavailable';
    }
    final decoders = ffmpeg.stdout.toString().toLowerCase();
    if (decoders.contains(' h264 ')) {
      return 'H264 decoder available; native H264-MVC is not guaranteed';
    }
    return 'H264/MVC decoder support could not be detected';
  }

  Future<ProcessResult?> transcode({
    required String input,
    required String output,
  }) async {
    final args = <String>[
      '-y',
      '-i',
      input,
      '-vf',
      ffmpegFilter,
      '-map',
      '0:v:0',
      '-map',
      '0:a?',
      '-c:v',
      'libx264',
      '-preset',
      'medium',
      '-crf',
      '18',
      '-c:a',
      'copy',
      output,
    ];
    return Process.run('ffmpeg', args);
  }
}
