import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rein_player/core/playback_backend.dart';

class NativePlaybackBackendController extends GetxController {
  static NativePlaybackBackendController get to => Get.find();

  static const MethodChannel _channel = MethodChannel('rein_player/backend');

  final RxBool isPlaying = false.obs;
  final RxBool completed = false.obs;
  final Rx<Duration?> position = Rx<Duration?>(null);
  final Rx<Duration?> duration = Rx<Duration?>(null);
  final RxInt textureId = (-1).obs;

  PlaybackBackendKind _backend = PlaybackBackendKind.mpv;
  Timer? _stateTimer;

  Future<void> setBackend(PlaybackBackendKind backend) async {
    _backend = backend;
    await _channel.invokeMethod('setBackend', backend.name);
    textureId.value = await _channel.invokeMethod<int>('getTextureId') ?? -1;
    if (backend == PlaybackBackendKind.mpv) {
      _stateTimer?.cancel();
      return;
    }
    _stateTimer?.cancel();
    _stateTimer = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => _pollState(),
    );
  }

  Future<void> open(String location) async {
    await _channel.invokeMethod('open', {
      'backend': _backend.name,
      'location': location,
    });
  }

  Future<void> play() async {
    await _channel.invokeMethod('play');
    isPlaying.value = true;
  }

  Future<void> pause() async {
    await _channel.invokeMethod('pause');
    isPlaying.value = false;
  }

  Future<void> stop() async {
    await _channel.invokeMethod('stop');
    isPlaying.value = false;
  }

  Future<void> seek(double seconds) async {
    await _channel.invokeMethod('seek', seconds);
  }

  Future<void> setVolume(double volume) async {
    await _channel.invokeMethod('setVolume', volume);
  }

  Future<void> setBrightness(double value) async {
    await _channel.invokeMethod('setBrightness', value);
  }

  Future<void> setContrast(double value) async {
    await _channel.invokeMethod('setContrast', value);
  }

  Future<void> setSaturation(double value) async {
    await _channel.invokeMethod('setSaturation', value);
  }

  Future<void> setHue(double value) async {
    await _channel.invokeMethod('setHue', value);
  }

  Future<void> setProperty(String name, String value) async {
    await _channel.invokeMethod('setProperty', {
      'name': name,
      'value': value,
    });
  }

  Future<void> _pollState() async {
    try {
      final playing = await _channel.invokeMethod<bool>('getPlaying') ?? false;
      final positionSeconds =
          await _channel.invokeMethod<double>('getPosition') ?? 0;
      final durationSeconds =
          await _channel.invokeMethod<double>('getDuration') ?? 0;
      isPlaying.value = playing;
      position.value = Duration(milliseconds: (positionSeconds * 1000).round());
      duration.value = durationSeconds > 0
          ? Duration(milliseconds: (durationSeconds * 1000).round())
          : null;
      if (!playing &&
          duration.value != null &&
          position.value != null &&
          position.value! >= duration.value!) {
        completed.value = true;
      } else {
        completed.value = false;
      }
    } on PlatformException {
      // Native backend polling is best-effort.
    }
  }

  @override
  void onClose() {
    _stateTimer?.cancel();
    super.onClose();
  }
}
