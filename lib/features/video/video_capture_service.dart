import 'dart:io';

import 'package:file_picker/file_picker.dart';

class VideoCaptureService {
  Process? recorderProcess;

  static Future<Directory> getCaptureDirectory() async {
    final home = Platform.environment['HOME'] ?? Directory.systemTemp.path;
    final directory = Directory('$home/Videos/ReinPlayer');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<String?> captureFrame({
    required String mediaLocation,
    required Duration position,
  }) async {
    final directory = await getCaptureDirectory();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final output = '${directory.path}/reinplayer_${timestamp}.jpg';
    final result = await Process.run('ffmpeg', [
      '-y',
      '-ss',
      (position.inMilliseconds / 1000).toStringAsFixed(3),
      '-i',
      mediaLocation,
      '-frames:v',
      '1',
      '-q:v',
      '2',
      output,
    ]);
    if (result.exitCode != 0) {
      throw ProcessException(
        'ffmpeg',
        const [],
        result.stderr.toString(),
        result.exitCode,
      );
    }
    return output;
  }

  Future<String?> createThumbnail({
    required String mediaLocation,
    int columns = 4,
    int rows = 4,
  }) async {
    final directory = await getCaptureDirectory();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final output = '${directory.path}/thumbnail_${timestamp}.jpg';
    final result = await Process.run('ffmpeg', [
      '-y',
      '-i',
      mediaLocation,
      '-vf',
      'fps=1/30,scale=320:-1,tile=${columns}x$rows',
      '-frames:v',
      '1',
      '-q:v',
      '2',
      output,
    ]);
    if (result.exitCode != 0) {
      throw ProcessException(
        'ffmpeg',
        const [],
        result.stderr.toString(),
        result.exitCode,
      );
    }
    return output;
  }

  Future<List<String>> captureConsecutive({
    required String mediaLocation,
    required Duration start,
    required Duration interval,
    required int count,
  }) async {
    final directory = await getCaptureDirectory();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final outputs = <String>[];
    for (var i = 0; i < count; i++) {
      final position = start + interval * i;
      final output = '${directory.path}/sequence_${timestamp}_${i + 1}.jpg';
      final result = await Process.run('ffmpeg', [
        '-y',
        '-ss',
        (position.inMilliseconds / 1000).toStringAsFixed(3),
        '-i',
        mediaLocation,
        '-frames:v',
        '1',
        '-q:v',
        '2',
        output,
      ]);
      if (result.exitCode != 0) {
        throw ProcessException(
          'ffmpeg',
          const [],
          result.stderr.toString(),
          result.exitCode,
        );
      }
      outputs.add(output);
    }
    return outputs;
  }

  Future<String?> startRecording({
    required String mediaLocation,
  }) async {
    final directory = await getCaptureDirectory();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final output = '${directory.path}/recording_${timestamp}.mkv';
    recorderProcess = await Process.start(
      'ffmpeg',
      [
        '-y',
        '-i',
        mediaLocation,
        '-map',
        '0',
        '-c:v',
        'libx264',
        '-preset',
        'veryfast',
        '-crf',
        '23',
        '-c:a',
        'aac',
        '-b:a',
        '128k',
        output,
      ],
      mode: ProcessStartMode.normal,
    );
    return output;
  }

  Future<void> stopRecording() async {
    final process = recorderProcess;
    if (process == null) return;
    process.stdin.writeln('q');
    await process.stdin.flush();
    await process.stdin.close();
    await process.exitCode;
    recorderProcess = null;
  }

  Future<String?> pickCaptureDirectory() async {
    return FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Capture storage',
    );
  }
}
