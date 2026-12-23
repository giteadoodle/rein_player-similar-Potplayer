import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:rein_player/core/video_player.dart';
import 'package:rein_player/core/playback_backend.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';

class VideoProcessingController extends GetxController {
  static VideoProcessingController get to => Get.find();

  Future<void> setProperty(String name, String value) async {
    final backend = SettingsController.to.settings.playbackBackend;
    if (backend == PlaybackBackendKind.mpv) {
      await VideoPlayer.getInstance.setProperty(name, value);
    } else {
      await NativePlaybackBackendController.to.setProperty(name, value);
    }
  }

  static String buildCombinedFilter({
    bool flipHorizontal = false,
    bool flipVertical = false,
    int rotation = 0,
  }) {
    final filters = <String>[];
    if (flipHorizontal) filters.add('hflip');
    if (flipVertical) filters.add('vflip');
    if (rotation == 90) filters.add('transpose=1');
    if (rotation == 180) filters.add('hflip,vflip');
    if (rotation == 270) filters.add('transpose=2');
    return filters.join(',');
  }

  Future<void> applyTransform({
    bool flipHorizontal = false,
    bool flipVertical = false,
    int rotation = 0,
  }) async {
    final filter = buildCombinedFilter(
      flipHorizontal: flipHorizontal,
      flipVertical: flipVertical,
      rotation: rotation,
    );
    await setProperty('vf', filter);
  }

  Future<void> applyColor({
    required double brightness,
    required double contrast,
    required double saturation,
    required double hue,
  }) async {
    await SettingsController.to.updateVideoProcessing(
      brightness: brightness,
      contrast: contrast,
      saturation: saturation,
      hue: hue,
    );
    await setProperty(
      'brightness',
      brightness.toStringAsFixed(2),
    );
    await setProperty(
      'contrast',
      contrast.toStringAsFixed(2),
    );
    await setProperty(
      'saturation',
      saturation.toStringAsFixed(2),
    );
    await setProperty(
      'hue',
      hue.toStringAsFixed(2),
    );
  }

  Future<void> applyResize({
    required int width,
    required int height,
  }) async {
    if (width <= 0 || height <= 0) {
      await setProperty('vf', '');
      return;
    }
    await setProperty(
      'vf',
      'scale=$width:$height:flags=bicubic',
    );
  }

  Future<void> applyDeinterlace({
    required bool enabled,
    required bool blend,
  }) async {
    await setProperty('deinterlace', enabled ? 'yes' : 'no');
    if (enabled) {
      await setProperty(
        'vf',
        blend ? 'yadif=0:-1:0' : 'yadif=1:-1:0',
      );
    } else {
      await setProperty('vf', '');
    }
  }

  Future<void> applyCrop({
    required int width,
    required int height,
    required int x,
    required int y,
  }) async {
    if (width <= 0 || height <= 0) {
      await setProperty('vf', '');
      return;
    }
    await setProperty(
      'vf',
      'crop=$width:$height:$x:$y',
    );
  }

  Future<void> applyEffect(String effect) async {
    switch (effect) {
      case 'deband':
        await setProperty('vf', 'deband=iteration=2');
        break;
      case 'denoise':
        await setProperty('vf', 'hqdn3d=4:3:6:4.5');
        break;
      case 'sharpen':
        await setProperty('vf', 'unsharp=5:5:1.2:5:5:0.0');
        break;
      case 'yadif':
        await setProperty('vf', 'yadif=1:-1:0');
        break;
      default:
        await setProperty('vf', '');
    }
  }

  Future<void> reset() async {
    await setProperty('vf', '');
    await setProperty('deinterlace', 'no');
    await setProperty('brightness', '0');
    await setProperty('contrast', '0');
    await setProperty('saturation', '0');
    await setProperty('hue', '0');
  }

  Future<void> loadPixelShader() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['glsl', 'hook'],
      allowMultiple: false,
    );
    if (result == null || result.files.single.path == null) return;
    await setProperty(
      'glsl-shaders',
      result.files.single.path!,
    );
  }

  Future<void> clearPixelShader() async {
    await setProperty('glsl-shaders', '');
  }

  Future<void> loadVapourSynthScript() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['vpy'],
      allowMultiple: false,
    );
    if (result == null || result.files.single.path == null) return;
    await setProperty(
      'vf',
      'vapoursynth=${result.files.single.path}',
    );
  }
}
