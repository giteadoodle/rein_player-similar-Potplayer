import 'dart:io';

class WhisperSubtitleService {
  static const backends = <String>[
    'cpu',
    'blas',
    'vulkan',
    'cuda',
  ];

  static const models = <String>[
    'tiny',
    'base',
    'small',
    'medium',
    'large',
    'large-v1',
    'large-v2',
    'large-v3',
    'large-v3-turbo',
  ];

  static String normalizeModel(String model) {
    return model == 'large' ? 'large-v3' : model;
  }

  static Future<Directory> getRuntimeDirectory() async {
    final home = Platform.environment['HOME'] ?? Directory.systemTemp.path;
    final directory = Directory('$home/.local/share/reinplayer/whisper');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<ProcessResult> installRuntime({String backend = 'cpu'}) async {
    final runtime = await getRuntimeDirectory();
    const python = 'python3';
    final venv = Directory('${runtime.path}/.venv');
    if (!await venv.exists()) {
      final create = await Process.run(
        python,
        ['-m', 'venv', venv.path],
      );
      if (create.exitCode != 0) {
        throw ProcessException(
          python,
          const ['-m', 'venv'],
          create.stderr.toString(),
          create.exitCode,
        );
      }
    }

    final pip = '${venv.path}/bin/pip';
    if (backend == 'vulkan') {
      return _installWhisperCppVulkan(runtime);
    }

    if (backend == 'cuda') {
      return Process.run(pip, [
        'install',
        '--upgrade',
        'faster-whisper',
        'nvidia-cublas-cu12',
        'nvidia-cudnn-cu12',
      ]);
    }

    return Process.run(pip, [
      'install',
      '--upgrade',
      'faster-whisper',
    ]);
  }

  Future<ProcessResult> _installWhisperCppVulkan(
    Directory runtime,
  ) async {
    final source = Directory('${runtime.path}/whisper.cpp');
    if (!await source.exists()) {
      final clone = await Process.run('git', [
        'clone',
        '--depth',
        '1',
        'https://github.com/ggerganov/whisper.cpp.git',
        source.path,
      ]);
      if (clone.exitCode != 0) {
        return clone;
      }
    }

    final build = Directory('${source.path}/build');
    if (!await build.exists()) {
      await build.create(recursive: true);
    }
    final configure = await Process.run('cmake', [
      '-S',
      source.path,
      '-B',
      build.path,
      '-DGGML_VULKAN=ON',
      '-DBUILD_SHARED_LIBS=OFF',
      '-DCMAKE_BUILD_TYPE=Release',
    ]);
    if (configure.exitCode != 0) {
      return configure;
    }
    return Process.run('cmake', [
      '--build',
      build.path,
      '--config',
      'Release',
      '-j',
    ]);
  }

  Future<ProcessResult> transcribe({
    required String input,
    required String output,
    required String model,
    required String language,
    String backend = 'cpu',
  }) async {
    final runtime = await getRuntimeDirectory();
    if (backend == 'vulkan') {
      return _transcribeWhisperCppVulkan(
        runtime: runtime,
        input: input,
        output: output,
        model: normalizeModel(model),
        language: language,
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
      throw FileSystemException('Whisper transcription script missing', script);
    }

    return Process.run(python, [
      script,
      '--input',
      input,
      '--output',
      output,
      '--model',
      normalizeModel(model),
      '--language',
      language,
      '--backend',
      backend,
    ]);
  }

  Future<ProcessResult> _transcribeWhisperCppVulkan({
    required Directory runtime,
    required String input,
    required String output,
    required String model,
    required String language,
  }) async {
    final source = Directory('${runtime.path}/whisper.cpp');
    final candidates = <String>[
      '${source.path}/build/bin/whisper-cli',
      '${source.path}/build/bin/main',
    ];
    final binary = candidates.firstWhere(
      (path) => File(path).existsSync(),
      orElse: () => '',
    );
    if (binary.isEmpty) {
      throw FileSystemException(
        'whisper.cpp Vulkan binary missing; install the runtime first',
        candidates.join(', '),
      );
    }

    final modelName = model == 'large' ? 'large-v3' : model;
    final ggmlModel = '${source.path}/models/ggml-$modelName.bin';
    if (!await File(ggmlModel).exists()) {
      final downloader = '${source.path}/models/download-ggml-model.sh';
      final download = await Process.run(
        'bash',
        [downloader, modelName],
        workingDirectory: source.path,
      );
      if (download.exitCode != 0) {
        return download;
      }
    }

    final wav =
        '${runtime.path}/reinplayer_whisper_${DateTime.now().millisecondsSinceEpoch}.wav';
    final convert = await Process.run('ffmpeg', [
      '-y',
      '-i',
      input,
      '-ar',
      '16000',
      '-ac',
      '1',
      '-c:a',
      'pcm_s16le',
      wav,
    ]);
    if (convert.exitCode != 0) {
      return convert;
    }

    final base =
        '${runtime.path}/reinplayer_whisper_output_${DateTime.now().millisecondsSinceEpoch}';
    final arguments = <String>[
      '-m',
      ggmlModel,
      '-f',
      wav,
      '-osrt',
      '-of',
      base,
      '-l',
      language == 'auto' ? 'auto' : language,
    ];
    final transcribe = await Process.run(
      binary,
      arguments,
      workingDirectory: source.path,
    );
    if (transcribe.exitCode == 0) {
      final generated = File('$base.srt');
      if (await generated.exists()) {
        await generated.copy(output);
      }
    }
    await File(wav).delete();
    return transcribe;
  }
}
