import 'package:flutter/material.dart';

class ScreenCaptureSettingsModal extends StatelessWidget {
  const ScreenCaptureSettingsModal({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Screen Capture Settings'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
