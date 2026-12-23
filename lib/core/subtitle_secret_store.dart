import 'dart:convert';
import 'dart:io';

abstract interface class SubtitleCredentialsStore {
  Future<void> store(String name, String value);
  Future<String?> read(String name);
  Future<void> delete(String name);
}

class SubtitleSecretStore implements SubtitleCredentialsStore {
  static const _service = 'rein-player-subtitles';

  @override
  Future<void> store(String name, String value) async {
    final process = await _start([
      'store',
      '--label=Rein Player subtitle provider',
      'service',
      _service,
      'account',
      name,
    ]);
    final stderrFuture = process.stderr.transform(utf8.decoder).join();
    final stdoutFuture = process.stdout.transform(utf8.decoder).join();
    process.stdin.writeln(value);
    await process.stdin.close();
    final exitCode = await process.exitCode;
    final stderr = await stderrFuture;
    await stdoutFuture;
    if (exitCode != 0) {
      throw StateError('Could not store subtitle credentials in the keyring: '
          '${stderr.trim()}');
    }
  }

  @override
  Future<String?> read(String name) async {
    final process = await _start([
      'lookup',
      'service',
      _service,
      'account',
      name,
    ]);
    final stdout = await process.stdout.transform(utf8.decoder).join();
    final stderr = await process.stderr.transform(utf8.decoder).join();
    final exitCode = await process.exitCode;
    if (exitCode == 1 && stdout.isEmpty) return null;
    if (exitCode != 0) {
      throw StateError('Could not read subtitle credentials from the keyring: '
          '${stderr.trim()}');
    }
    return stdout.trimRight().isEmpty ? null : stdout.trimRight();
  }

  @override
  Future<void> delete(String name) async {
    final process = await _start([
      'clear',
      'service',
      _service,
      'account',
      name,
    ]);
    final stderr = await process.stderr.transform(utf8.decoder).join();
    await process.stdout.drain<void>();
    final exitCode = await process.exitCode;
    if (exitCode != 0 && exitCode != 1) {
      throw StateError(
          'Could not remove subtitle credentials from the keyring: '
          '${stderr.trim()}');
    }
  }

  Future<Process> _start(List<String> arguments) async {
    try {
      return await Process.start('secret-tool', arguments, runInShell: false);
    } on ProcessException catch (error) {
      throw StateError(
        'The system keyring tool is unavailable. '
        'Install the libsecret-tools package. $error',
      );
    }
  }
}
