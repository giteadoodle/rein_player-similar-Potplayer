import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';

enum Subtitle3DMode {
  disabled,
  sbs,
  tab,
}

class SubtitleFade3DDialog extends StatefulWidget {
  final Future<void> Function({
    required bool fadeEnabled,
    required double fadeInPercent,
    required double fadeOutPercent,
    required Subtitle3DMode mode,
  }) onApply;

  const SubtitleFade3DDialog({
    super.key,
    required this.onApply,
  });

  @override
  State<SubtitleFade3DDialog> createState() => _SubtitleFade3DDialogState();
}

class _SubtitleFade3DDialogState extends State<SubtitleFade3DDialog> {
  final storage = RpLocalStorage();
  bool fadeEnabled = false;
  double fadeIn = 20;
  double fadeOut = 20;
  Subtitle3DMode mode = Subtitle3DMode.disabled;

  @override
  void initState() {
    super.initState();
    fadeEnabled = storage.readData<bool>('subtitleFadeEnabled') ?? false;
    fadeIn = storage.readData<double>('subtitleFadeInPercent') ?? 20;
    fadeOut = storage.readData<double>('subtitleFadeOutPercent') ?? 20;
    mode = Subtitle3DMode.values[storage.readData<int>('subtitle3DMode') ?? 0];
  }

  Future<void> _apply() async {
    await storage.saveData('subtitleFadeEnabled', fadeEnabled);
    await storage.saveData('subtitleFadeInPercent', fadeIn);
    await storage.saveData('subtitleFadeOutPercent', fadeOut);
    await storage.saveData('subtitle3DMode', mode.index);
    await widget.onApply(
      fadeEnabled: fadeEnabled,
      fadeInPercent: fadeIn,
      fadeOutPercent: fadeOut,
      mode: mode,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Subtitle Fade / 3D Mode'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Enable subtitle fade'),
              value: fadeEnabled,
              onChanged: (value) => setState(() => fadeEnabled = value),
            ),
            Text('Fade in: ${fadeIn.toStringAsFixed(0)}%'),
            Slider(
              value: fadeIn,
              min: 0,
              max: 100,
              onChanged: fadeEnabled
                  ? (value) => setState(() => fadeIn = value)
                  : null,
            ),
            Text('Fade out: ${fadeOut.toStringAsFixed(0)}%'),
            Slider(
              value: fadeOut,
              min: 0,
              max: 100,
              onChanged: fadeEnabled
                  ? (value) => setState(() => fadeOut = value)
                  : null,
            ),
            DropdownButtonFormField<Subtitle3DMode>(
              value: mode,
              items: const [
                DropdownMenuItem(
                  value: Subtitle3DMode.disabled,
                  child: Text('Disable 3D subtitle mode'),
                ),
                DropdownMenuItem(
                  value: Subtitle3DMode.sbs,
                  child: Text('SBS - Side by Side'),
                ),
                DropdownMenuItem(
                  value: Subtitle3DMode.tab,
                  child: Text('TAB - Top and Bottom'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => mode = value);
              },
              decoration: const InputDecoration(labelText: 'Stereo 3D mode'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: _apply,
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
