import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';

class NativeBackendVideo extends StatelessWidget {
  const NativeBackendVideo({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = NativePlaybackBackendController.to;
    return Obx(() {
      final id = controller.textureId.value;
      if (id == null) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.lastError.value.isNotEmpty) {
        return Center(
          child: Text(
            controller.lastError.value,
            textAlign: TextAlign.center,
          ),
        );
      }
      return SizedBox.expand(
        child: Texture(
          textureId: id,
          filterQuality: FilterQuality.low,
        ),
      );
    });
  }
}
