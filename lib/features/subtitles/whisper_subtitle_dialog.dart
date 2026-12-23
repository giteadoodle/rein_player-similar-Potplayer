import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/subtitles/whisper_subtitle_service.dart';

class WhisperSubtitleDialog extends StatefulWidget {
  final String mediaLocation;
  final ValueChanged<String> onGenerated;

  const WhisperSubtitleDialog({
    super.key,
    required this.mediaLocation,
    required this.onGenerated,
  });

  @override
  State<WhisperSubtitleDialog> createState() => _WhisperSubtitleDialogState();
}

class _WhisperSubtitleDialogState extends State<WhisperSubtitleDialog> {
  String model = 'tiny';
  String backend = 'cpu';
  final languageController = TextEditingController(text: 'auto');
  bool installing = false;
  bool transcribing = false;
  String status = '';
  String error = '';

  @override
  void dispose() {
    languageController.dispose();
    super.dispose();
  }

  Future<void> _install() async {
    setState(() {
      installing = true;
      status = 'Installing Faster-Whisper runtime...';
      error = '';
    });
    try {
      final result =
          await WhisperSubtitleService().installRuntime(backend: backend);
      if (!mounted) return;
      setState(() {
        installing = false;
        if (result.exitCode == 0) {
          status = 'Faster-Whisper runtime installed';
        } else {
          error = result.stderr.toString();
          status = '';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        installing = false;
        error = e.toString();
        status = '';
      });
    }
  }

  Future<void> _generate() async {
    setState(() {
      transcribing = true;
      status = 'Generating subtitles...';
      error = '';
    });

    try {
      final runtime = await WhisperSubtitleService.getRuntimeDirectory();
      final output = File(
        '${runtime.path}/generated_${DateTime.now().millisecondsSinceEpoch}.srt',
      );
      final result = await WhisperSubtitleService().transcribe(
        input: widget.mediaLocation,
        output: output.path,
        model: model,
        language: languageController.text.trim(),
        backend: backend,
      );
      if (result.exitCode != 0) {
        throw ProcessException(
          'whisper',
          const [],
          result.stderr.toString(),
          result.exitCode,
        );
      }
      if (!await output.exists()) {
        throw FileSystemException(
          'Whisper did not create a subtitle file',
          output.path,
        );
      }
      final subtitle = await output.readAsString();
      if (!mounted) return;
      widget.onGenerated(subtitle);
      Get.back();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        transcribing = false;
        status = '';
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = installing || transcribing;
    return AlertDialog(
      title: const Text('Create subtitles from audio'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: backend,
              items: const [
                DropdownMenuItem(
                  value: 'cpu',
                  child: Text('CPU (Faster-Whisper)'),
                ),
                DropdownMenuItem(
                  value: 'blas',
                  child: Text('CPU + BLAS/OpenBLAS'),
                ),
                DropdownMenuItem(
                  value: 'vulkan',
                  child: Text('Vulkan (whisper.cpp)'),
                ),
                DropdownMenuItem(
                  value: 'cuda',
                  child: Text('CUDA (NVIDIA)'),
                ),
              ],
              onChanged: busy
                  ? null
                  : (value) {
                      if (value != null) setState(() => backend = value);
                    },
              decoration: const InputDecoration(labelText: 'Whisper backend'),
            ),
            DropdownButtonFormField<String>(
              value: model,
              items: [
                for (final item in WhisperSubtitleService.models)
                  DropdownMenuItem(value: item, child: Text(item)),
              ],
              onChanged: busy
                  ? null
                  : (value) {
                      if (value != null) setState(() => model = value);
                    },
              decoration: const InputDecoration(labelText: 'Whisper model'),
            ),
            TextField(
              controller: languageController,
              enabled: !busy,
              decoration: const InputDecoration(
                labelText: 'Language (auto or ISO code)',
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'CPU/BLAS/CUDA use Faster-Whisper. Vulkan uses whisper.cpp '
              'and is built locally. CUDA and large models require '
              'significant GPU/CPU RAM and disk space.',
            ),
            if (busy) ...[
              const SizedBox(height: 16),
              const CircularProgressIndicator(),
            ],
            if (status.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(status),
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
          onPressed: busy ? null : () => Get.back(),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: busy ? null : _install,
          child: const Text('Install runtime'),
        ),
        ElevatedButton(
          onPressed: busy ? null : _generate,
          child: const Text('Generate'),
        ),
      ],
    );
  }
}
