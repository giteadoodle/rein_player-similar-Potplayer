import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/features/subtitles/real_time_whisper_service.dart';
import 'package:rein_player/features/subtitles/whisper_subtitle_service.dart';

class RealTimeWhisperDialog extends StatefulWidget {
  final String mediaLocation;
  final ValueChanged<String> onGenerated;

  const RealTimeWhisperDialog({
    super.key,
    required this.mediaLocation,
    required this.onGenerated,
  });

  @override
  State<RealTimeWhisperDialog> createState() => _RealTimeWhisperDialogState();
}

class _RealTimeWhisperDialogState extends State<RealTimeWhisperDialog> {
  String model = 'tiny';
  String backend = 'cpu';
  int chunkSeconds = 30;
  final languageController = TextEditingController(text: 'auto');
  bool running = false;
  String status = '';
  String error = '';
  bool liveMode = false;
  Timer? liveTimer;
  String accumulatedSubtitle = '';

  @override
  void dispose() {
    liveTimer?.cancel();
    languageController.dispose();
    super.dispose();
  }

  Future<void> _processLiveChunk() async {
    final position =
        ControlsController.to.videoPosition.value ?? const Duration();
    final subtitle = await RealTimeWhisperService().transcribeLiveChunk(
      mediaLocation: widget.mediaLocation,
      start: position,
      duration: Duration(seconds: chunkSeconds),
      model: model,
      language: languageController.text.trim(),
      backend: backend,
    );
    if (subtitle.trim().isEmpty) return;
    accumulatedSubtitle = '$accumulatedSubtitle\n$subtitle'.trim();
    if (!mounted) return;
    widget.onGenerated(accumulatedSubtitle);
  }

  void _toggleLiveMode() {
    if (liveMode) {
      liveTimer?.cancel();
      liveTimer = null;
      setState(() {
        liveMode = false;
        running = false;
        status = 'Live chunk transcription stopped';
      });
      return;
    }

    setState(() {
      liveMode = true;
      running = true;
      accumulatedSubtitle = '';
      status = 'Live chunk transcription started';
      error = '';
    });
    liveTimer = Timer.periodic(
      Duration(seconds: chunkSeconds),
      (_) async {
        try {
          await _processLiveChunk();
          if (!mounted) return;
          setState(() {
            status =
                'Live chunk transcribed at ${ControlsController.to.videoPosition.value?.inSeconds ?? 0}s';
          });
        } catch (e) {
          if (!mounted) return;
          setState(() {
            error = e.toString();
          });
        }
      },
    );
    unawaited(_processLiveChunk());
  }

  Future<void> _generate() async {
    setState(() {
      running = true;
      status = 'Splitting audio and transcribing chunks...';
      error = '';
    });
    try {
      final subtitle = await RealTimeWhisperService().transcribeInChunks(
        mediaLocation: widget.mediaLocation,
        model: model,
        language: languageController.text.trim(),
        backend: backend,
        chunkDuration: Duration(seconds: chunkSeconds),
      );
      if (!mounted) return;
      widget.onGenerated(subtitle);
      Get.back();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        running = false;
        status = '';
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create subtitles in real-time chunks'),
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
                  child: Text('CPU'),
                ),
                DropdownMenuItem(
                  value: 'blas',
                  child: Text('CPU + BLAS'),
                ),
                DropdownMenuItem(
                  value: 'cuda',
                  child: Text('CUDA'),
                ),
              ],
              onChanged: running
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => backend = value);
                      }
                    },
              decoration: const InputDecoration(labelText: 'Backend'),
            ),
            DropdownButtonFormField<String>(
              value: model,
              items: [
                for (final item in WhisperSubtitleService.models)
                  DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  ),
              ],
              onChanged: running
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => model = value);
                      }
                    },
              decoration: const InputDecoration(labelText: 'Whisper model'),
            ),
            TextField(
              controller: languageController,
              enabled: !running,
              decoration: const InputDecoration(
                labelText: 'Language (auto or ISO code)',
              ),
            ),
            Text(
              'Chunk length: $chunkSeconds seconds',
            ),
            Slider(
              value: chunkSeconds.toDouble(),
              min: 10,
              max: 60,
              divisions: 10,
              onChanged: running
                  ? null
                  : (value) {
                      setState(() => chunkSeconds = value.round());
                    },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Live chunk mode'),
              subtitle: const Text(
                'Transcribe audio from the current playback position',
              ),
              value: liveMode,
              onChanged: running && !liveMode ? null : (_) => _toggleLiveMode(),
            ),
            if (running) ...[
              const SizedBox(height: 12),
              const CircularProgressIndicator(),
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
          onPressed: running ? null : () => Get.back(),
          child: const Text('Close'),
        ),
        if (liveMode)
          OutlinedButton(
            onPressed: _toggleLiveMode,
            child: const Text('Stop live'),
          ),
        ElevatedButton(
          onPressed: running ? null : _generate,
          child: const Text('Generate'),
        ),
      ],
    );
  }
}
