import 'package:flutter/material.dart';

class EditFavoritesModal extends StatelessWidget {
  const EditFavoritesModal({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Favorites'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
