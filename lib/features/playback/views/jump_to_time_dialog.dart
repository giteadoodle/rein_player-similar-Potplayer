import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/utils/helpers/playback_time_parser.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class JumpToTimeDialog extends StatefulWidget {
  const JumpToTimeDialog({super.key});

  @override
  State<JumpToTimeDialog> createState() => _JumpToTimeDialogState();
}

class _JumpToTimeDialogState extends State<JumpToTimeDialog> {
  final TextEditingController _timeController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _jump() async {
    final target = PlaybackTimeParser.parse(_timeController.text);
    final duration = ControlsController.to.videoDuration.value;
    if (target == null || (duration != null && target > duration)) {
      setState(() {
        _errorText = LocaleKeys.dialogInvalidJumpTime.tr;
      });
      return;
    }

    await ControlsController.to.seekToPosition(target);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(LocaleKeys.dialogJumpToTimeTitle.tr),
      content: TextField(
        controller: _timeController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: LocaleKeys.dialogJumpToTimeHint.tr,
          errorText: _errorText,
        ),
        onSubmitted: (_) => _jump(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(LocaleKeys.cancel.tr),
        ),
        FilledButton(
          onPressed: _jump,
          child: Text(LocaleKeys.dialogJumpToTimeTitle.tr),
        ),
      ],
    );
  }
}
