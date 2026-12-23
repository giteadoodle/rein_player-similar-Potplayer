import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SubtitleUrlDownloadDialog extends StatefulWidget {
  final Future<void> Function(String subtitleContent)? onDownloaded;

  const SubtitleUrlDownloadDialog({
    super.key,
    this.onDownloaded,
  });

  @override
  State<SubtitleUrlDownloadDialog> createState() =>
      _SubtitleUrlDownloadDialogState();
}

class _SubtitleUrlDownloadDialogState extends State<SubtitleUrlDownloadDialog> {
  final urlController = TextEditingController();
  bool loading = false;
  String error = '';

  @override
  void dispose() {
    urlController.dispose();
    super.dispose();
  }

  Future<void> _download() async {
    final uri = Uri.tryParse(urlController.text.trim());
    if (uri == null || !uri.hasScheme) {
      setState(() => error = 'Enter a valid http(s) subtitle URL');
      return;
    }

    setState(() {
      loading = true;
      error = '';
    });

    try {
      final client = HttpClient();
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Download failed (${response.statusCode})',
        );
      }
      final content = await utf8.decoder.bind(response).join();
      client.close(force: true);

      if (widget.onDownloaded != null) {
        await widget.onDownloaded!(content);
      }
      if (!mounted) return;
      Get.back();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Download Subtitle from URL'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: urlController,
              decoration: const InputDecoration(
                labelText: 'Direct subtitle URL',
                hintText: 'https://provider.example/file.srt',
              ),
            ),
            if (loading) ...[
              const SizedBox(height: 16),
              const CircularProgressIndicator(),
            ],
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
          onPressed: loading ? null : _download,
          child: const Text('Download'),
        ),
      ],
    );
  }
}
