import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('rein_player/native_playback');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'initialize' => 17,
        'getState' => {
            'isPlaying': true,
            'completed': false,
            'position': 5.25,
            'duration': 120.0,
            'error': '',
          },
        _ => true,
      };
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('opens selected native backend and reflects texture and playback state',
      () async {
    final controller = NativePlaybackBackendController();
    await controller.setBackend(PlaybackBackendKind.gstreamer);
    await controller.open('/tmp/video.mp4');

    expect(controller.textureId.value, 17);
    expect(controller.isPlaying.value, isTrue);
    expect(controller.position.value, const Duration(milliseconds: 5250));
    expect(controller.duration.value, const Duration(seconds: 120));
    expect(
      calls.map((call) => call.method),
      containsAll(['initialize', 'setBackend', 'open', 'getState']),
    );
    expect(
      calls.firstWhere((call) => call.method == 'open').arguments,
      {'location': '/tmp/video.mp4'},
    );

    controller.onClose();
  });

  test('routes playback speed to the selected native backend', () async {
    final controller = NativePlaybackBackendController();
    await controller.setBackend(PlaybackBackendKind.vlc);
    await controller.setRate(1.5);

    expect(
      calls.firstWhere((call) => call.method == 'setRate').arguments,
      {'rate': 1.5},
    );

    controller.onClose();
  });

  test(
    'moves files to Trash through the Linux native handler',
    () async {
      final controller = NativePlaybackBackendController();
      await controller.moveToTrash('/tmp/test-video.mp4');

      expect(
        calls.map((call) => call.method),
        contains('moveToTrash'),
      );
      expect(
        calls.firstWhere((call) => call.method == 'moveToTrash').arguments,
        {'location': '/tmp/test-video.mp4'},
      );
    },
    skip: !Platform.isLinux,
  );
}
