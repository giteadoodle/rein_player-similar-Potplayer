import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/video_processing_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class ControlPanelModal extends StatelessWidget {
  const ControlPanelModal({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = VideoProcessingController.to;
    return Dialog(
      backgroundColor: RpColors.gray_900,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Video Control Panel',
                        style: TextStyle(
                          color: RpColors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: LocaleKeys.close.tr,
                      onPressed: Get.back,
                      icon: const Icon(Icons.close, color: RpColors.white),
                    ),
                  ],
                ),
                _AdjustmentSlider(
                  label: 'Brightness',
                  value: controller.brightness.value,
                  min: -100,
                  max: 100,
                  onChanged: (value) =>
                      controller.updateValues(brightness: value),
                  onChangeEnd: (_) => controller.save(),
                ),
                _AdjustmentSlider(
                  label: 'Contrast',
                  value: controller.contrast.value,
                  min: -100,
                  max: 100,
                  onChanged: (value) =>
                      controller.updateValues(contrast: value),
                  onChangeEnd: (_) => controller.save(),
                ),
                _AdjustmentSlider(
                  label: 'Saturation',
                  value: controller.saturation.value,
                  min: -100,
                  max: 100,
                  onChanged: (value) =>
                      controller.updateValues(saturation: value),
                  onChangeEnd: (_) => controller.save(),
                ),
                _AdjustmentSlider(
                  label: 'Hue',
                  value: controller.hue.value,
                  min: -180,
                  max: 180,
                  onChanged: (value) => controller.updateValues(hue: value),
                  onChangeEnd: (_) => controller.save(),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: controller.reset,
                      icon: const Icon(Icons.restore),
                      label: const Text('Reset'),
                      style: TextButton.styleFrom(
                        foregroundColor: RpColors.white_300,
                      ),
                    ),
                    TextButton(
                      onPressed: Get.back,
                      child: Text(
                        LocaleKeys.close.tr,
                        style: const TextStyle(color: RpColors.accent),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdjustmentSlider extends StatelessWidget {
  const _AdjustmentSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(label, style: const TextStyle(color: RpColors.white)),
        ),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: (max - min).round(),
            activeColor: RpColors.accent,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            value.round().toString(),
            textAlign: TextAlign.end,
            style: const TextStyle(color: RpColors.white_300),
          ),
        ),
      ],
    );
  }
}
