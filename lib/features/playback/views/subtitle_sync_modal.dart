import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/subtitle_controller.dart';
import 'package:rein_player/features/settings/controller/subtitle_styling_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';
import 'package:rein_player/utils/localization/tr_args.dart';

class SubtitleSyncModal extends StatelessWidget {
  const SubtitleSyncModal({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SubtitleController.to;
    final styling = SubtitleStylingController.to;

    return AlertDialog(
      backgroundColor: RpColors.gray_900,
      title: Text(
        LocaleKeys.subtitleSyncTitle.tr,
        style: const TextStyle(color: RpColors.white),
      ),
      content: Obx(() {
        final delay = styling.settings.value.delaySeconds;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              LocaleKeys.subtitleSyncCurrent
                  .trArgsFmt([delay.toStringAsFixed(1)]),
              style: const TextStyle(color: RpColors.white),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _SyncButton(
                  label: '-50s',
                  onPressed: () => controller.adjustSubtitleDelay(-50),
                ),
                _SyncButton(
                  label: '-5s',
                  onPressed: () => controller.adjustSubtitleDelay(-5),
                ),
                _SyncButton(
                  label: '-0.5s',
                  onPressed: () => controller.adjustSubtitleDelay(-0.5),
                ),
                _SyncButton(
                  label: LocaleKeys.subtitleSyncReset.tr,
                  onPressed: controller.resetSubtitleDelay,
                ),
                _SyncButton(
                  label: '+0.5s',
                  onPressed: () => controller.adjustSubtitleDelay(0.5),
                ),
                _SyncButton(
                  label: '+5s',
                  onPressed: () => controller.adjustSubtitleDelay(5),
                ),
                _SyncButton(
                  label: '+50s',
                  onPressed: () => controller.adjustSubtitleDelay(50),
                ),
              ],
            ),
          ],
        );
      }),
      actions: [
        TextButton(
          onPressed: Get.back,
          child: Text(LocaleKeys.close.tr),
        ),
      ],
    );
  }
}

class _SyncButton extends StatelessWidget {
  const _SyncButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onPressed,
        child: Text(label),
      );
}
