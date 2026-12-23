import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('copySubtitleText rejects empty subtitle content', () async {
    expect(await SubtitleController.copySubtitleText('  \n'), isFalse);
  });

  test('copySubtitleText copies text to the system clipboard', () async {
    const text = '1\n00:00:01,000 --> 00:00:03,000\nHello';
    String? clipboardText;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        clipboardText = (call.arguments as Map)['text'] as String?;
      }
      if (call.method == 'Clipboard.getData') {
        return {'text': clipboardText};
      }
      return null;
    });

    expect(await SubtitleController.copySubtitleText(text), isTrue);
    expect((await Clipboard.getData(Clipboard.kTextPlain))?.text, text);
  });
}
