import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/subtitles/subtitle_search_service.dart';

class SubtitleSearchDialog extends StatefulWidget {
  final String initialTitle;

  const SubtitleSearchDialog({
    super.key,
    required this.initialTitle,
  });

  @override
  State<SubtitleSearchDialog> createState() => _SubtitleSearchDialogState();
}

class _SubtitleSearchDialogState extends State<SubtitleSearchDialog> {
  late final TextEditingController titleController;
  SubtitleSearchProvider provider = SubtitleSearchProvider.openSubtitles;
  String error = '';

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.initialTitle);
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (titleController.text.trim().isEmpty) {
      setState(() => error = 'Enter a title');
      return;
    }
    final opened = await SubtitleSearchService().openSearch(
      provider,
      titleController.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      error = opened ? '' : 'Could not open provider website';
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Search subtitle provider'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<SubtitleSearchProvider>(
              value: provider,
              items: const [
                DropdownMenuItem(
                  value: SubtitleSearchProvider.openSubtitles,
                  child: Text('OpenSubtitles'),
                ),
                DropdownMenuItem(
                  value: SubtitleSearchProvider.napisy24,
                  child: Text('Napisy24'),
                ),
                DropdownMenuItem(
                  value: SubtitleSearchProvider.podnapisi,
                  child: Text('Podnapisi'),
                ),
                DropdownMenuItem(
                  value: SubtitleSearchProvider.subdl,
                  child: Text('SubDL'),
                ),
                DropdownMenuItem(
                  value: SubtitleSearchProvider.titlovi,
                  child: Text('Titlovi'),
                ),
                DropdownMenuItem(
                  value: SubtitleSearchProvider.ysub,
                  child: Text('YSUB'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => provider = value);
              },
              decoration: const InputDecoration(labelText: 'Provider'),
            ),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Movie or episode title',
              ),
              onSubmitted: (_) => _search(),
            ),
            if (error.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(error, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: _search,
          child: const Text('Open search'),
        ),
      ],
    );
  }
}
