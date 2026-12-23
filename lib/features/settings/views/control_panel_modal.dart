import 'package:flutter/material.dart';

class ControlPanelModal extends StatelessWidget {
  const ControlPanelModal({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Control Panel'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
