import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/settings/controller/settings_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class ToolsController extends GetxController {
  static ToolsController get to => Get.find();

  static const MethodChannel _channel =
      MethodChannel('rein_player/native_playback');

  void openBrowserWindow(BuildContext context) {
    unawaited(_openBrowserWindow(context));
  }

  Future<void> _openBrowserWindow(BuildContext context) async {
    final urlController = TextEditingController(text: 'https://');
    try {
      final url = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: const Text(
            'Open Browser Window',
            style: TextStyle(color: RpColors.white),
          ),
          content: TextField(
            controller: urlController,
            autofocus: true,
            keyboardType: TextInputType.url,
            style: const TextStyle(color: RpColors.white),
            decoration: const InputDecoration(labelText: 'Web address'),
            onSubmitted: (value) => Navigator.pop(dialogContext, value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, urlController.text.trim()),
              child: const Text('Open'),
            ),
          ],
        ),
      );
      if (url == null) return;
      final uri = Uri.tryParse(url.trim());
      if (uri == null ||
          !const {'http', 'https'}.contains(uri.scheme) ||
          uri.host.isEmpty) {
        throw const FormatException('Enter a valid HTTP or HTTPS address.');
      }
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw StateError('No browser could open ${uri.toString()}.');
      }
    } catch (error) {
      RpSnackbar.error(message: 'Could not open browser address: $error');
    } finally {
      urlController.dispose();
    }
  }

  Future<void> captureFullScreen() => _capture();

  Future<void> captureArea1() {
    final settings = SettingsController.to.settings;
    return _capture(
      x: settings.captureArea1X,
      y: settings.captureArea1Y,
      width: settings.captureArea1Width,
      height: settings.captureArea1Height,
      areaNumber: 1,
    );
  }

  Future<void> captureArea2() {
    final settings = SettingsController.to.settings;
    return _capture(
      x: settings.captureArea2X,
      y: settings.captureArea2Y,
      width: settings.captureArea2Width,
      height: settings.captureArea2Height,
      areaNumber: 2,
    );
  }

  Future<void> _capture({
    int? x,
    int? y,
    int? width,
    int? height,
    int? areaNumber,
  }) async {
    if (!Platform.isLinux) {
      RpSnackbar.error(
        message: 'Desktop screen capture is available on Linux only.',
      );
      return;
    }
    if (areaNumber != null &&
        (width == null ||
            height == null ||
            width <= 0 ||
            height <= 0 ||
            x == null ||
            y == null)) {
      RpSnackbar.error(
        message: 'Configure a positive width and height for capture area '
            '$areaNumber first.',
      );
      return;
    }

    try {
      final outputDirectory = await _outputDirectory();
      final timestamp = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .replaceAll('.', '-');
      final suffix = areaNumber == null ? 'fullscreen' : 'area-$areaNumber';
      final outputPath =
          path.join(outputDirectory.path, 'rein-player-$suffix-$timestamp.png');
      final savedPath = await _channel.invokeMethod<String>(
        'captureScreen',
        {
          'outputPath': outputPath,
          'x': x ?? 0,
          'y': y ?? 0,
          'width': width ?? 0,
          'height': height ?? 0,
        },
      );
      if (savedPath == null || savedPath.isEmpty) {
        throw StateError('The screen capture backend returned no file path.');
      }
      RpSnackbar.success(message: 'Screenshot saved to $savedPath');
    } catch (error) {
      RpSnackbar.error(message: 'Screen capture failed: $error');
    }
  }

  Future<Directory> _outputDirectory() async {
    final configured = SettingsController.to.settings.captureOutputDirectory;
    final home = Platform.environment['HOME'];
    final outputPath = configured.isNotEmpty
        ? configured
        : path.join(home ?? Directory.current.path, 'Pictures', 'ReinPlayer');
    final directory = Directory(outputPath);
    await directory.create(recursive: true);
    return directory;
  }
}
