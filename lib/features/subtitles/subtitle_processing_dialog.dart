import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';

class SubtitleProcessingDialog extends StatefulWidget {
  final Future<void> Function({
    required bool forceLibass,
    required bool overrideStyle,
    required bool ignoreHtml,
    required bool forceMargins,
  }) onApply;

  const SubtitleProcessingDialog({
    super.key,
    required this.onApply,
  });

  @override
  State<SubtitleProcessingDialog> createState() =>
      _SubtitleProcessingDialogState();
}

class _SubtitleProcessingDialogState extends State<SubtitleProcessingDialog> {
  final storage = RpLocalStorage();
  bool forceLibass = true;
  bool overrideStyle = true;
  bool ignoreHtml = false;
  bool forceMargins = false;

  @override
  void initState() {
    super.initState();
    forceLibass = storage.readData<bool>('subtitleForceLibass') ?? true;
    overrideStyle = storage.readData<bool>('subtitleOverrideStyle') ?? true;
    ignoreHtml = storage.readData<bool>('subtitleIgnoreHtml') ?? false;
    forceMargins = storage.readData<bool>('subtitleForceMargins') ?? false;
  }

  Future<void> _apply() async {
    await storage.saveData('subtitleForceLibass', forceLibass);
    await storage.saveData('subtitleOverrideStyle', overrideStyle);
    await storage.saveData('subtitleIgnoreHtml', ignoreHtml);
    await storage.saveData('subtitleForceMargins', forceMargins);
    await widget.onApply(
      forceLibass: forceLibass,
      overrideStyle: overrideStyle,
      ignoreHtml: ignoreHtml,
      forceMargins: forceMargins,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Subtitle Processing Settings'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Use libass for ASS/SSA subtitle style'),
              value: forceLibass,
              onChanged: (value) => setState(() => forceLibass = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Override subtitle style'),
              value: overrideStyle,
              onChanged: (value) => setState(() => overrideStyle = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ignore HTML tags'),
              value: ignoreHtml,
              onChanged: (value) => setState(() => ignoreHtml = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Force subtitle margins'),
              value: forceMargins,
              onChanged: (value) => setState(() => forceMargins = value),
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
