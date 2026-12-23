import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

class WhisperModel {
  const WhisperModel({
    required this.id,
    required this.size,
    required this.sha1,
  });

  final String id;
  final String size;
  final String sha1;

  String get fileName => 'ggml-$id.bin';
  String get displayName => id == 'large-v3' ? 'large / large-v3' : id;

  static const supported = <WhisperModel>[
    WhisperModel(
      id: 'tiny',
      size: '75 MiB',
      sha1: 'bd577a113a864445d4c299885e0cb97d4ba92b5f',
    ),
    WhisperModel(
      id: 'base',
      size: '142 MiB',
      sha1: '465707469ff3a37a2b9b8d8f89f2f99de7299dac',
    ),
    WhisperModel(
      id: 'small',
      size: '466 MiB',
      sha1: '55356645c2b361a969dfd0ef2c5a50d530afd8d5',
    ),
    WhisperModel(
      id: 'medium',
      size: '1.5 GiB',
      sha1: 'fd9727b6e1217c2f614f9b698455c4ffd82463b4',
    ),
    WhisperModel(
      id: 'large-v1',
      size: '2.9 GiB',
      sha1: 'b1caaf735c4cc1429223d5a74f0f4d0b9b59a299',
    ),
    WhisperModel(
      id: 'large-v2',
      size: '2.9 GiB',
      sha1: '0f4c8e34f21cf1a914c59d8b3ce882345ad349d6',
    ),
    WhisperModel(
      id: 'large-v3',
      size: '2.9 GiB',
      sha1: 'ad82bf6a9043ceed055076d0fd39f5f186ff8062',
    ),
    WhisperModel(
      id: 'large-v3-turbo',
      size: '1.5 GiB',
      sha1: '4af2b29d7ec73d781377bfd1758ca957a807e941',
    ),
  ];
}

typedef WhisperProgressCallback = void Function(String phase);

class WhisperSubtitleService {
  WhisperSubtitleService({
    HttpClient Function()? httpClientFactory,
    String? dataDirectory,
    String? executablePath,
  })  : _httpClientFactory = httpClientFactory ?? HttpClient.new,
        _dataDirectory = dataDirectory,
        _executablePath = executablePath;

  static const _modelBaseUri =
      'https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-';
  static const _maxRedirects = 5;

  final HttpClient Function() _httpClientFactory;
  final String? _dataDirectory;
  final String? _executablePath;

  Future<String> generateSubtitle({
    required String mediaPath,
    required String modelId,
    required String language,
    WhisperProgressCallback? onProgress,
  }) async {
    final media = File(mediaPath);
    if (!await media.exists()) {
      throw FileSystemException(
          'The selected media file does not exist.', mediaPath);
    }
    if (!const ['auto', 'en', 'id'].contains(language)) {
      throw ArgumentError.value(language, 'language', 'Unsupported language.');
    }
    final model = WhisperModel.supported.firstWhere(
      (candidate) => candidate.id == modelId,
      orElse: () => throw ArgumentError.value(modelId, 'modelId'),
    );

    final modelPath = await _ensureModel(model, onProgress);
    final temporaryDirectory =
        await Directory.systemTemp.createTemp('reinplayer-whisper-');
    try {
      final audioPath = p.join(temporaryDirectory.path, 'audio.wav');
      onProgress?.call('converting');
      final conversion = await Process.run('ffmpeg', [
        '-nostdin',
        '-y',
        '-v',
        'error',
        '-i',
        media.path,
        '-vn',
        '-ac',
        '1',
        '-ar',
        '16000',
        '-c:a',
        'pcm_s16le',
        audioPath,
      ]);
      if (conversion.exitCode != 0) {
        throw StateError(
          'Could not extract audio with ffmpeg: '
          '${_outputText(conversion.stderr)}',
        );
      }

      onProgress?.call('transcribing');
      final outputPrefix = p.join(temporaryDirectory.path, 'subtitles');
      final process = await Process.run(
        await _resolveExecutable(),
        [
          '-m',
          modelPath,
          '-f',
          audioPath,
          '-osrt',
          '-of',
          outputPrefix,
          '-l',
          language,
          '-t',
          '4',
          '-ng',
        ],
      );
      if (process.exitCode != 0) {
        throw StateError(
          'Whisper transcription failed: ${_outputText(process.stderr)}',
        );
      }

      final subtitleFile = File('$outputPrefix.srt');
      if (!await subtitleFile.exists()) {
        throw StateError('Whisper completed without producing an SRT file.');
      }
      final subtitle = await subtitleFile.readAsString();
      if (subtitle.trim().isEmpty) {
        throw StateError('Whisper did not recognize any speech.');
      }
      return subtitle;
    } finally {
      await temporaryDirectory.delete(recursive: true);
    }
  }

  Future<String> _ensureModel(
    WhisperModel model,
    WhisperProgressCallback? onProgress,
  ) async {
    final dataRoot =
        _dataDirectory ?? p.join(_defaultDataDirectory(), 'reinplayer');
    final modelsDirectory = Directory(p.join(dataRoot, 'whisper', 'models'));
    await modelsDirectory.create(recursive: true);
    final modelFile = File(p.join(modelsDirectory.path, model.fileName));
    if (await modelFile.exists()) {
      final digest = await sha1.bind(modelFile.openRead()).first;
      if (digest.toString() == model.sha1) return modelFile.path;
      await modelFile.delete();
    }

    onProgress?.call('downloading');
    final downloadDirectory =
        await modelsDirectory.createTemp('.whisper-download-');
    final partialFile = File(p.join(downloadDirectory.path, model.fileName));
    final client = _httpClientFactory();
    try {
      final randomAccessFile = await partialFile.open(mode: FileMode.write);
      var fileClosed = false;
      try {
        var uri = Uri.parse('$_modelBaseUri${model.id}.bin');
        HttpClientResponse? response;
        for (var redirect = 0; redirect <= _maxRedirects; redirect++) {
          if (uri.scheme != 'https') {
            throw const FormatException(
                'Whisper model download must use HTTPS.');
          }
          final request = await client.getUrl(uri);
          request.followRedirects = false;
          response = await request.close();
          if (response.isRedirect) {
            final location = response.headers.value(HttpHeaders.locationHeader);
            if (location == null || redirect == _maxRedirects) {
              throw const HttpException(
                  'Invalid or excessive model download redirects.');
            }
            uri = uri.resolve(location);
            continue;
          }
          if (response.statusCode != HttpStatus.ok) {
            throw HttpException(
              'Model download failed with HTTP ${response.statusCode}.',
              uri: uri,
            );
          }
          break;
        }

        final modelResponse = response;
        if (modelResponse == null ||
            modelResponse.statusCode != HttpStatus.ok) {
          throw const HttpException('Could not download the Whisper model.');
        }
        await for (final chunk in modelResponse) {
          await randomAccessFile.writeFrom(chunk);
        }
        await randomAccessFile.flush();
        await randomAccessFile.close();
        fileClosed = true;
        final digest = await sha1.bind(partialFile.openRead()).first;
        if (digest.toString() != model.sha1) {
          throw const FormatException(
            'Downloaded Whisper model failed its integrity check.',
          );
        }
        await partialFile.rename(modelFile.path);
        return modelFile.path;
      } finally {
        if (!fileClosed) await randomAccessFile.close();
      }
    } finally {
      client.close(force: true);
      await downloadDirectory.delete(recursive: true);
    }
  }

  Future<String> _resolveExecutable() async {
    if (_executablePath != null) return _executablePath;
    final applicationDirectory = File(Platform.resolvedExecutable).parent;
    final bundledExecutable = File(
      p.join(applicationDirectory.path, 'libexec', 'whisper-cli'),
    );
    if (await bundledExecutable.exists()) return bundledExecutable.path;
    return 'whisper-cli';
  }

  String _defaultDataDirectory() {
    final home = Platform.environment['HOME'];
    final xdgDataHome = Platform.environment['XDG_DATA_HOME'];
    if (xdgDataHome != null && xdgDataHome.isNotEmpty) return xdgDataHome;
    if (home != null && home.isNotEmpty) return p.join(home, '.local', 'share');
    throw StateError('Could not determine the user data directory.');
  }

  String _outputText(Object? output) {
    final text = output?.toString().trim() ?? '';
    if (text.isEmpty) return 'No additional details were reported.';
    return text.length > 1200 ? text.substring(text.length - 1200) : text;
  }
}
