import 'dart:io';

import 'package:rein_player/features/subtitles/subtitle_cue.dart';
import 'package:rein_player/features/subtitles/whisper_subtitle_service.dart';

class RealTimeWhisperService {
  Future<String> transcribeLiveChunk({
    required String mediaLocation,
    required Duration start,
    required Duration duration,
    required String model,
    required String language,
    required String backend,
  }) async {
    final runtime = await WhisperSubtitleService.getRuntimeDirectory();
    final chunk = File(
      '${runtime.path}/live_${DateTime.now().millisecondsSinceEpoch}.wav',
    );
    final split = await Process.run('ffmpeg', [
      '-y',
      '-ss',
      (start.inMilliseconds / 1000).toStringAsFixed(3),
      '-i',
      mediaLocation,
      '-t',
      (duration.inMilliseconds / 1000).toStringAsFixed(3),
      '-vn',
      '-ac',
      '1',
      '-ar',
      '16000',
      '-c:a',
      'pcm_s16le',
      chunk.path,
    ]);
    if (split.exitCode != 0) {
      throw ProcessException(
        'ffmpeg',
        const [],
        split.stderr.toString(),
        split.exitCode,
      );
    }

    final python = '${runtime.path}/.venv/bin/python';
    final scriptCandidates = <String>[
      '${Directory.current.path}/tool/whisper_transcribe.py',
      '/usr/lib/reinplayer/tool/whisper_transcribe.py',
    ];
    final script = scriptCandidates.firstWhere(
      (path) => File(path).existsSync(),
      orElse: () => scriptCandidates.last,
    );
    final output = File(
      '${chunk.path.substring(0, chunk.path.length - 4)}.srt',
    );
    final result = await Process.run(python, [
      script,
      '--input',
      chunk.path,
      '--output',
      output.path,
      '--model',
      WhisperSubtitleService.normalizeModel(model),
      '--language',
      language,
      '--backend',
      backend == 'vulkan' ? 'cpu' : backend,
    ]);
    await chunk.delete();
    if (result.exitCode != 0) {
      throw ProcessException(
        'whisper',
        const [],
        result.stderr.toString(),
        result.exitCode,
      );
    }
    if (!await output.exists()) return '';
    final parsed = SubtitleCueParser.parse(
      await output.readAsString(),
    );
    final shifted = SubtitleCueParser.shift(parsed, start);
    await output.delete();
    for (var i = 0; i < shifted.length; i++) {
      shifted[i] = shifted[i].copyWith(index: i + 1);
    }
    return SubtitleCueParser.toSrt(shifted);
  }

  Future<String> transcribeInChunks({
    required String mediaLocation,
    required String model,
    required String language,
    required String backend,
    Duration chunkDuration = const Duration(seconds: 30),
  }) async {
    final runtime = await WhisperSubtitleService.getRuntimeDirectory();
    final chunkDirectory = Directory(
      '${runtime.path}/realtime_${DateTime.now().millisecondsSinceEpoch}',
    );
    await chunkDirectory.create(recursive: true);
    final pattern = '${chunkDirectory.path}/chunk_%05d.wav';

    final split = await Process.run('ffmpeg', [
      '-y',
      '-i',
      mediaLocation,
      '-vn',
      '-ac',
      '1',
      '-ar',
      '16000',
      '-c:a',
      'pcm_s16le',
      '-f',
      'segment',
      '-segment_time',
      chunkDuration.inSeconds.toString(),
      '-reset_timestamps',
      '1',
      pattern,
    ]);
    if (split.exitCode != 0) {
      throw ProcessException(
        'ffmpeg',
        const [],
        split.stderr.toString(),
        split.exitCode,
      );
    }

    final chunks = await chunkDirectory
        .list()
        .where((entity) => entity is File)
        .cast<File>()
        .toList();
    chunks.sort((a, b) => a.path.compareTo(b.path));
    if (chunks.isEmpty) {
      throw const FileSystemException(
        'No audio chunks were generated',
      );
    }

    final python = '${runtime.path}/.venv/bin/python';
    final scriptCandidates = <String>[
      '${Directory.current.path}/tool/whisper_transcribe.py',
      '/usr/lib/reinplayer/tool/whisper_transcribe.py',
    ];
    final script = scriptCandidates.firstWhere(
      (path) => File(path).existsSync(),
      orElse: () => scriptCandidates.last,
    );
    if (!File(script).existsSync()) {
      throw FileSystemException(
        'Whisper transcription script missing',
        script,
      );
    }

    final allCues = <SubtitleCue>[];
    for (var i = 0; i < chunks.length; i++) {
      final chunk = chunks[i];
      final output = File(
        '${chunk.path.substring(0, chunk.path.length - 4)}.srt',
      );
      final result = await Process.run(python, [
        script,
        '--input',
        chunk.path,
        '--output',
        output.path,
        '--model',
        WhisperSubtitleService.normalizeModel(model),
        '--language',
        language,
        '--backend',
        backend == 'vulkan' ? 'cpu' : backend,
      ]);
      if (result.exitCode != 0) {
        throw ProcessException(
          'whisper',
          const [],
          result.stderr.toString(),
          result.exitCode,
        );
      }
      if (!await output.exists()) continue;
      final cues = SubtitleCueParser.parse(
        await output.readAsString(),
      );
      final shifted = SubtitleCueParser.shift(
        cues,
        Duration(seconds: chunkDuration.inSeconds * i),
      );
      allCues.addAll(shifted);
    }

    for (var i = 0; i < allCues.length; i++) {
      allCues[i] = allCues[i].copyWith(index: i + 1);
    }
    return SubtitleCueParser.toSrt(allCues);
  }
}
