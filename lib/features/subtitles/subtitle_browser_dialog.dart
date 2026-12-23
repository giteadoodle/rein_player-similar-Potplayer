import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/subtitles/subtitle_cue.dart';

class SubtitleBrowserDialog extends StatefulWidget {
  final String subtitleContent;
  final Future<void> Function(String content) onApplied;
  final Future<void> Function(double seconds)? onOffsetChanged;

  const SubtitleBrowserDialog({
    super.key,
    required this.subtitleContent,
    required this.onApplied,
    this.onOffsetChanged,
  });

  @override
  State<SubtitleBrowserDialog> createState() => _SubtitleBrowserDialogState();
}

class _SubtitleBrowserDialogState extends State<SubtitleBrowserDialog> {
  late List<SubtitleCue> cues;
  int selectedIndex = -1;
  double offsetSeconds = 0;
  String search = '';
  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cues = SubtitleCueParser.parse(widget.subtitleContent);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<SubtitleCue> get filteredCues {
    if (search.trim().isEmpty) return cues;
    final query = search.toLowerCase();
    return cues.where((cue) => cue.text.toLowerCase().contains(query)).toList();
  }

  Future<void> _shift(Duration offset) async {
    setState(() {
      cues = SubtitleCueParser.shift(cues, offset);
      offsetSeconds += offset.inMicroseconds / 1000000;
    });
    await widget.onOffsetChanged?.call(offset.inMicroseconds / 1000000);
  }

  Future<void> _apply() async {
    final content = SubtitleCueParser.toSrt(cues);
    await widget.onApplied(content);
  }

  Future<void> _save() async {
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Save Subtitle',
      fileName: 'subtitle.srt',
      type: FileType.custom,
      allowedExtensions: const ['srt'],
    );
    if (path == null) return;
    await File(path).writeAsString(
      SubtitleCueParser.toSrt(cues),
      flush: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = filteredCues;
    return AlertDialog(
      title: const Text('Subtitle Browser / Editor'),
      content: SizedBox(
        width: 720,
        height: 520,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) => setState(() => search = value),
                    decoration: const InputDecoration(
                      labelText: 'Search subtitle text',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => _shift(
                    const Duration(milliseconds: -500),
                  ),
                  child: const Text('-0.5s'),
                ),
                const SizedBox(width: 4),
                OutlinedButton(
                  onPressed: () => _shift(
                    const Duration(milliseconds: 500),
                  ),
                  child: const Text('+0.5s'),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(
                    'Offset ${offsetSeconds.toStringAsFixed(3)}s',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final cue = visible[index];
                  final isSelected = selectedIndex == cue.index;
                  return Card(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    child: ListTile(
                      title: Text(
                        '${SubtitleCueParser.formatTimestamp(cue.start)} '
                        '--> '
                        '${SubtitleCueParser.formatTimestamp(cue.end)}',
                      ),
                      subtitle: TextField(
                        key: ValueKey(
                          'subtitle-cue-${cue.index}',
                        ),
                        controller: TextEditingController(text: cue.text),
                        maxLines: null,
                        onChanged: (value) {
                          final cueIndex = cues.indexWhere(
                            (item) => item.index == cue.index,
                          );
                          if (cueIndex >= 0) {
                            cues[cueIndex] =
                                cues[cueIndex].copyWith(text: value);
                          }
                        },
                        decoration: null,
                      ),
                      onTap: () => setState(() => selectedIndex = cue.index),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Close'),
        ),
        OutlinedButton(
          onPressed: _save,
          child: const Text('Save SRT'),
        ),
        ElevatedButton(
          onPressed: _apply,
          child: const Text('Apply sync'),
        ),
      ],
    );
  }
}
