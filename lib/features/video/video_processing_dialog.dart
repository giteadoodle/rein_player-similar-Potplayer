import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';

class VideoProcessingDialog extends StatefulWidget {
  const VideoProcessingDialog({super.key});

  @override
  State<VideoProcessingDialog> createState() => _VideoProcessingDialogState();
}

class _VideoProcessingDialogState extends State<VideoProcessingDialog> {
  double brightness = 0;
  double contrast = 0;
  double saturation = 0;
  double hue = 0;
  bool flipHorizontal = false;
  bool flipVertical = false;
  int rotation = 0;
  bool deinterlace = false;
  bool blendDeinterlace = true;
  int width = 0;
  int height = 0;
  int cropWidth = 0;
  int cropHeight = 0;
  int cropX = 0;
  int cropY = 0;
  String effect = 'none';

  Future<void> _applyTransform() async {
    await VideoProcessingController.to.applyTransform(
      flipHorizontal: flipHorizontal,
      flipVertical: flipVertical,
      rotation: rotation,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: AlertDialog(
        title: const Text('Video Processing'),
        content: SizedBox(
          width: 620,
          height: 520,
          child: Column(
            children: [
              const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'Color'),
                  Tab(text: 'Transform'),
                  Tab(text: 'Resize/Crop'),
                  Tab(text: 'Effects'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _colorTab(context),
                    _transformTab(context),
                    _resizeTab(context),
                    _effectTab(context),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await VideoProcessingController.to.reset();
            },
            child: const Text('Reset'),
          ),
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _colorTab(BuildContext context) {
    Widget slider({
      required String label,
      required double value,
      required ValueChanged<double> onChanged,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ${value.toStringAsFixed(2)}'),
          Slider(
            value: value,
            min: -100,
            max: 100,
            onChanged: onChanged,
          ),
        ],
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          slider(
            label: 'Brightness',
            value: brightness,
            onChanged: (value) => setState(() => brightness = value),
          ),
          slider(
            label: 'Contrast',
            value: contrast,
            onChanged: (value) => setState(() => contrast = value),
          ),
          slider(
            label: 'Saturation',
            value: saturation,
            onChanged: (value) => setState(() => saturation = value),
          ),
          slider(
            label: 'Hue',
            value: hue,
            onChanged: (value) => setState(() => hue = value),
          ),
          ElevatedButton(
            onPressed: () => VideoProcessingController.to.applyColor(
              brightness: brightness,
              contrast: contrast,
              saturation: saturation,
              hue: hue,
            ),
            child: const Text('Apply color'),
          ),
        ],
      ),
    );
  }

  Widget _transformTab(BuildContext context) {
    return Column(
      children: [
        SwitchListTile(
          title: const Text('Flip horizontal'),
          value: flipHorizontal,
          onChanged: (value) => setState(() => flipHorizontal = value),
        ),
        SwitchListTile(
          title: const Text('Flip vertical'),
          value: flipVertical,
          onChanged: (value) => setState(() => flipVertical = value),
        ),
        DropdownButtonFormField<int>(
          value: rotation,
          items: const [
            DropdownMenuItem(value: 0, child: Text('0°')),
            DropdownMenuItem(value: 90, child: Text('90°')),
            DropdownMenuItem(value: 180, child: Text('180°')),
            DropdownMenuItem(value: 270, child: Text('270°')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => rotation = value);
          },
          decoration: const InputDecoration(labelText: 'Rotation'),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: _applyTransform,
          child: const Text('Apply transform'),
        ),
      ],
    );
  }

  Widget _resizeTab(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Resize width'),
                  onChanged: (value) => width = int.tryParse(value) ?? 0,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Resize height'),
                  onChanged: (value) => height = int.tryParse(value) ?? 0,
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () => VideoProcessingController.to.applyResize(
              width: width,
              height: height,
            ),
            child: const Text('Apply resize'),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Enable deinterlace'),
            value: deinterlace,
            onChanged: (value) => setState(() => deinterlace = value),
          ),
          SwitchListTile(
            title: const Text('Blend deinterlace'),
            value: blendDeinterlace,
            onChanged: (value) => setState(() => blendDeinterlace = value),
          ),
          ElevatedButton(
            onPressed: () => VideoProcessingController.to.applyDeinterlace(
              enabled: deinterlace,
              blend: blendDeinterlace,
            ),
            child: const Text('Apply deinterlace'),
          ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Crop width'),
                  onChanged: (value) => cropWidth = int.tryParse(value) ?? 0,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Crop height'),
                  onChanged: (value) => cropHeight = int.tryParse(value) ?? 0,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'X'),
                  onChanged: (value) => cropX = int.tryParse(value) ?? 0,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Y'),
                  onChanged: (value) => cropY = int.tryParse(value) ?? 0,
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () => VideoProcessingController.to.applyCrop(
              width: cropWidth,
              height: cropHeight,
              x: cropX,
              y: cropY,
            ),
            child: const Text('Apply crop'),
          ),
        ],
      ),
    );
  }

  Widget _effectTab(BuildContext context) {
    return Column(
      children: [
        DropdownButtonFormField<String>(
          value: effect,
          items: const [
            DropdownMenuItem(value: 'none', child: Text('None')),
            DropdownMenuItem(value: 'deband', child: Text('Deband')),
            DropdownMenuItem(value: 'denoise', child: Text('Denoise')),
            DropdownMenuItem(value: 'sharpen', child: Text('Sharpen')),
            DropdownMenuItem(value: 'yadif', child: Text('Yadif')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => effect = value);
          },
          decoration: const InputDecoration(labelText: 'Effect'),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => VideoProcessingController.to.applyEffect(effect),
          child: const Text('Apply effect'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: VideoProcessingController.to.loadPixelShader,
          icon: const Icon(Icons.gradient),
          label: const Text('Load MPV GLSL shader'),
        ),
        OutlinedButton.icon(
          onPressed: VideoProcessingController.to.clearPixelShader,
          icon: const Icon(Icons.clear),
          label: const Text('Clear pixel shader'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: VideoProcessingController.to.loadVapourSynthScript,
          icon: const Icon(Icons.movie_filter),
          label: const Text('Load VapourSynth .vpy'),
        ),
      ],
    );
  }
}
