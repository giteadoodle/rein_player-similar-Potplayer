import 'package:flutter/material.dart';

class PlaybackSystemInfoDialog extends StatelessWidget {
  const PlaybackSystemInfoDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Playback/System Info'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
