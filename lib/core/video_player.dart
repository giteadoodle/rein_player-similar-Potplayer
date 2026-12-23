import 'package:media_kit/media_kit.dart';

class VideoPlayer {
  static final VideoPlayer _instance = VideoPlayer._internal();
  static VideoPlayer get getInstance => _instance;

  Player? _player;

  VideoPlayer._internal();

  Future<void> ensureInitialized() async {
    try {
      await _player?.dispose();
      _player = null;
      _player = Player();

      if (_player!.platform is NativePlayer) {
        try {
          // Basic player properties
          await (_player!.platform as dynamic).setProperty(
            'force-seekable',
            'yes',
          );

          // Disable hardware video decoding (most important)
          await (_player!.platform as dynamic).setProperty(
            'hwdec',
            'no',
          );

          // Use software video output instead of GPU
          await (_player!.platform as dynamic).setProperty(
            'vo',
            'libmpv',
          );

          // Disable all hardware decode codecs
          await (_player!.platform as dynamic).setProperty(
            'hwdec-codecs',
            'no',
          );

          // Force software fallback for video decoding
          await (_player!.platform as dynamic).setProperty(
            'vd-lavc-software-fallback',
            'yes',
          );

          // Disable OpenGL/GPU contexts that might use CUDA
          await (_player!.platform as dynamic).setProperty(
            'gpu-api',
            'no',
          );

          // Additional safety options for stability
          await (_player!.platform as dynamic).setProperty(
            'vo-null-fallback',
            'yes',
          );

          await (_player!.platform as dynamic).setProperty(
            'ao-null-fallback',
            'yes',
          );
        } catch (e) {
          try {
            await (_player!.platform as dynamic)
                .setProperty('force-seekable', 'yes');
            await (_player!.platform as dynamic).setProperty('hwdec', 'no');
          } catch (fallbackError) {
            //do nothing
          }
        }
      }
    } catch (e) {
      try {
        _player = Player();
      } catch (fallbackError) {
        //do nothing
        throw Exception('VideoPlayer initialization failed completely');
      }
    }
  }

  Player get player {
    if (_player == null) {
      throw Exception('VideoPlayer not initialized');
    }
    return _player!;
  }

  Future<void> dispose() async {
    try {
      await _player?.dispose();
      _player = null;
    } catch (e) {
      //do nothing
      _player = null;
    }
  }

  Future<void> setProperty(String name, String value) async {
    final player = _player;
    if (player == null) {
      throw Exception('VideoPlayer not initialized');
    }

    final platform = player.platform;
    if (platform is NativePlayer) {
      await platform.setProperty(name, value);
      return;
    }

    throw Exception('Video property is not supported by this player platform');
  }

  Future<String> getProperty(String name) async {
    final player = _player;
    if (player == null) {
      throw Exception('VideoPlayer not initialized');
    }

    final platform = player.platform;
    if (platform is NativePlayer) {
      return platform.getProperty(name);
    }

    throw UnsupportedError(
      'Video properties are not supported by this player platform',
    );
  }

  Future<void> command(List<String> arguments) async {
    final player = _player;
    if (player == null) {
      throw Exception('VideoPlayer not initialized');
    }

    final platform = player.platform;
    if (platform is NativePlayer) {
      await platform.command(arguments);
      return;
    }

    throw UnsupportedError(
      'Player commands are not supported by this player platform',
    );
  }
}
