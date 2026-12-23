import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:rein_player/core/subtitle_document_translator.dart';

class ArgosTranslationService {
  ArgosTranslationService({Future<String> Function()? helperSource})
      : _helperSource = helperSource;

  static const _packageVersion = '1.9.6';
  final Future<String> Function()? _helperSource;
  Future<void>? _prepareFuture;

  Future<String> translateSubtitle(
    String subtitle, {
    required String sourceLanguage,
    required String targetLanguage,
    required SubtitleTranslationDisplay display,
  }) async {
    final translator = SubtitleDocumentTranslator(_translateTexts);
    return translator.translate(
      subtitle,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      display: display,
    );
  }

  Future<List<String>> _translateTexts(
    String sourceLanguage,
    String targetLanguage,
    List<String> texts,
  ) async {
    await _prepare();
    final response = await _runHelper({
      'action': 'translate',
      'from': sourceLanguage,
      'to': targetLanguage,
      'texts': texts,
    });
    final translated = response['texts'];
    if (translated is! List || translated.any((item) => item is! String)) {
      throw const FormatException('Argos returned invalid translated text.');
    }
    return translated.cast<String>();
  }

  Future<Map<String, dynamic>> _runHelper(Map<String, Object?> request) async {
    final directory = await _dataDirectory();
    final python = p.join(directory.path, 'argos-venv', 'bin', 'python');
    final helper = p.join(directory.path, 'argos_helper.py');
    final process = await Process.start(
      python,
      [helper],
      runInShell: false,
      environment: {'PYTHONNOUSERSITE': '1'},
      includeParentEnvironment: true,
    );
    final stdoutFuture = process.stdout.transform(utf8.decoder).join();
    final stderrFuture = process.stderr.transform(utf8.decoder).join();
    process.stdin.write(jsonEncode(request));
    await process.stdin.close();
    final exitCode = await process.exitCode;
    final stdout = await stdoutFuture;
    final stderr = await stderrFuture;
    Map<String, dynamic> envelope;
    try {
      final decoded = jsonDecode(stdout);
      if (decoded is! Map) throw const FormatException();
      envelope = Map<String, dynamic>.from(decoded);
    } on FormatException {
      throw StateError(
        'Argos translation failed${stderr.trim().isEmpty ? '.' : ': ${stderr.trim()}'}',
      );
    }
    if (exitCode != 0 || envelope['ok'] != true) {
      final message = envelope['error'];
      throw StateError(
        message is String && message.isNotEmpty
            ? message
            : 'Argos translation exited with code $exitCode.',
      );
    }
    final result = envelope['result'];
    if (result is! Map) {
      throw const FormatException('Argos returned an invalid response.');
    }
    return Map<String, dynamic>.from(result);
  }

  Future<void> _prepare() async {
    try {
      await (_prepareFuture ??= _prepareRuntime());
    } catch (_) {
      _prepareFuture = null;
      rethrow;
    }
  }

  Future<void> _prepareRuntime() async {
    final directory = await _dataDirectory();
    final python = await _findSystemPython();
    final venvPython = p.join(directory.path, 'argos-venv', 'bin', 'python');
    final venv = Directory(p.dirname(p.dirname(venvPython)));
    final helper = File(p.join(directory.path, 'argos_helper.py'));
    await directory.create(recursive: true);
    if (!await venv.exists()) {
      final result = await Process.run(
        python,
        ['-m', 'venv', venv.path],
        runInShell: false,
      );
      if (result.exitCode != 0) {
        throw StateError(
          'Could not create the Argos environment. Install python3-venv. '
          '${(result.stderr as String).trim()}',
        );
      }
    }
    final script = await (_helperSource?.call() ??
        rootBundle.loadString('assets/scripts/argos_helper.py'));
    await helper.writeAsString(script);
    final probe = await Process.run(
      venvPython,
      ['-c', 'import argostranslate.package'],
      runInShell: false,
    );
    if (probe.exitCode != 0) {
      final install = await Process.run(
        venvPython,
        [
          '-m',
          'pip',
          '--disable-pip-version-check',
          '--no-input',
          'install',
          'argostranslate==$_packageVersion',
        ],
        runInShell: false,
      );
      if (install.exitCode != 0) {
        throw StateError(
          'Could not install Argos Translate in its isolated environment. '
          '${(install.stderr as String).trim()}',
        );
      }
    }
  }

  Future<String> _findSystemPython() async {
    for (final candidate in ['/usr/bin/python3', 'python3']) {
      final result = await Process.run(
        candidate,
        ['-c', 'import sys; print(sys.version_info[:2])'],
        runInShell: false,
      );
      if (result.exitCode == 0) return candidate;
    }
    throw StateError(
      'Python 3 is required for offline translation. Install python3 and python3-venv.',
    );
  }

  Future<Directory> _dataDirectory() async {
    final dataHome = Platform.environment['XDG_DATA_HOME'];
    final home = Platform.environment['HOME'];
    if (dataHome != null && dataHome.isNotEmpty) {
      return Directory(p.join(dataHome, 'reinplayer'));
    }
    if (home != null && home.isNotEmpty) {
      return Directory(p.join(home, '.local', 'share', 'reinplayer'));
    }
    throw StateError('Could not determine the user data directory.');
  }
}
