import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';

class NativeBackendVideo extends StatelessWidget {
  const NativeBackendVideo({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final textureId = NativePlaybackBackendController.to.textureId.value;
      if (textureId < 0) {
        return const ColoredBox(
          color: Colors.black,
          child: Center(child: CircularProgressIndicator()),
        );
      }
      return ColoredBox(
        color: Colors.black,
        child: Texture(textureId: textureId),
      );
    });
  }
}
