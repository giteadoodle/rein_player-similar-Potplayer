import 'package:flutter_test/flutter_test.dart';
import 'package:rein_player/features/subtitles/whisper_subtitle_service.dart';

void main() {
  test('generic large model maps to large-v3', () {
    expect(WhisperSubtitleService.normalizeModel('large'), 'large-v3');
  });

  test('specific large model names are preserved', () {
    expect(
      WhisperSubtitleService.normalizeModel('large-v3-turbo'),
      'large-v3-turbo',
    );
  });

  test('supported model list includes CPU Faster-Whisper variants', () {
    expect(
      WhisperSubtitleService.models,
      containsAll([
        'tiny',
        'base',
        'small',
        'medium',
        'large-v1',
        'large-v2',
        'large-v3',
        'large-v3-turbo',
      ]),
    );
  });

  test('supported backend list includes CPU BLAS Vulkan and CUDA', () {
    expect(
      WhisperSubtitleService.backends,
      containsAll(['cpu', 'blas', 'vulkan', 'cuda']),
    );
  });
}
