import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/utils/constants/rp_keys.dart';
import 'package:rein_player/utils/local_storage/rp_local_storage.dart';

enum SubtitlePriority {
  defaultPriority,
  preferExternal,
  preferEmbedded,
  externalOnly,
}

class SubtitleLanguageSyncDialog extends StatefulWidget {
  final Future<void> Function({
    required String preferredLanguages,
    required String secondLanguages,
    required SubtitlePriority priority,
    required bool secondTrackEnabled,
    required double secondTrackPosition,
    required double syncOffset,
  }) onApply;

  const SubtitleLanguageSyncDialog({
    super.key,
    required this.onApply,
  });

  @override
  State<SubtitleLanguageSyncDialog> createState() =>
      _SubtitleLanguageSyncDialogState();
}

class _SubtitleLanguageSyncDialogState
    extends State<SubtitleLanguageSyncDialog> {
  final storage = RpLocalStorage();
  final preferredController = TextEditingController(text: 'eng,en,english');
  final secondController = TextEditingController();
  final positionController = TextEditingController(text: '5');
  final offsetController = TextEditingController(text: '0');
  SubtitlePriority priority = SubtitlePriority.defaultPriority;
  bool secondTrackEnabled = false;

  @override
  void initState() {
    super.initState();
    preferredController.text = storage.readData<String>(
          RpKeysConstants.subtitlePreferredLanguagesKey,
        ) ??
        'eng,en,english';
    secondController.text = storage.readData<String>(
          RpKeysConstants.subtitleSecondPreferredLanguagesKey,
        ) ??
        '';
    priority = SubtitlePriority.values[
        storage.readData<int>(RpKeysConstants.subtitlePriorityKey) ?? 0];
    secondTrackEnabled = storage.readData<bool>(
          RpKeysConstants.subtitleSecondTrackEnabledKey,
        ) ??
        false;
    positionController.text = (storage.readData<double>(
              RpKeysConstants.subtitleSecondTrackPositionKey,
            ) ??
            5)
        .toString();
    offsetController.text = (storage.readData<double>(
              RpKeysConstants.subtitleSyncOffsetKey,
            ) ??
            0)
        .toString();
  }

  @override
  void dispose() {
    preferredController.dispose();
    secondController.dispose();
    positionController.dispose();
    offsetController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final position = double.tryParse(positionController.text) ?? 5;
    final offset = double.tryParse(offsetController.text) ?? 0;
    await storage.saveData(
      RpKeysConstants.subtitlePreferredLanguagesKey,
      preferredController.text.trim(),
    );
    await storage.saveData(
      RpKeysConstants.subtitleSecondPreferredLanguagesKey,
      secondController.text.trim(),
    );
    await storage.saveData(
      RpKeysConstants.subtitlePriorityKey,
      priority.index,
    );
    await storage.saveData(
      RpKeysConstants.subtitleSecondTrackEnabledKey,
      secondTrackEnabled,
    );
    await storage.saveData(
      RpKeysConstants.subtitleSecondTrackPositionKey,
      position,
    );
    await storage.saveData(
      RpKeysConstants.subtitleSyncOffsetKey,
      offset,
    );
    await widget.onApply(
      preferredLanguages: preferredController.text.trim(),
      secondLanguages: secondController.text.trim(),
      priority: priority,
      secondTrackEnabled: secondTrackEnabled,
      secondTrackPosition: position,
      syncOffset: offset,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Language / Sync / Other'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: preferredController,
                decoration: const InputDecoration(
                  labelText: 'Preferred subtitle languages',
                  hintText: 'eng,en,english',
                ),
              ),
              TextField(
                controller: secondController,
                decoration: const InputDecoration(
                  labelText: 'Second preferred languages',
                ),
              ),
              DropdownButtonFormField<SubtitlePriority>(
                value: priority,
                items: const [
                  DropdownMenuItem(
                    value: SubtitlePriority.defaultPriority,
                    child: Text('Default (recommended)'),
                  ),
                  DropdownMenuItem(
                    value: SubtitlePriority.preferExternal,
                    child: Text('Prefer external subtitles'),
                  ),
                  DropdownMenuItem(
                    value: SubtitlePriority.preferEmbedded,
                    child: Text('Prefer embedded subtitles'),
                  ),
                  DropdownMenuItem(
                    value: SubtitlePriority.externalOnly,
                    child: Text('External only'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => priority = value);
                  }
                },
                decoration:
                    const InputDecoration(labelText: 'Subtitle priority'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Enable second subtitle track'),
                value: secondTrackEnabled,
                onChanged: (value) {
                  setState(() => secondTrackEnabled = value);
                },
              ),
              TextField(
                controller: positionController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Second subtitle position (%)',
                ),
              ),
              TextField(
                controller: offsetController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Subtitle sync offset (seconds)',
                  hintText: 'Negative makes subtitles appear earlier',
                ),
              ),
            ],
          ),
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
