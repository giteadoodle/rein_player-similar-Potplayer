import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/video/video_capture_service.dart';

class VideoCaptureDialog extends StatefulWidget {
  final String mediaLocation;
  final Duration position;

  const VideoCaptureDialog({
    super.key,
    required this.mediaLocation,
    required this.position,
  });

  @override
  State<VideoCaptureDialog> createState() => _VideoCaptureDialogState();
}

class _VideoCaptureDialogState extends State<VideoCaptureDialog> {
  final service = VideoCaptureService();
  int columns = 4;
  int rows = 4;
  bool recording = false;
  String status = '';
  String? recordingOutput;
  int sequenceCount = 10;
  int sequenceInterval = 5;

  Future<void> _captureFrame() async {
    setState(() => status = 'Capturing frame...');
    try {
      final output = await service.captureFrame(
        mediaLocation: widget.mediaLocation,
        position: widget.position,
      );
      setState(() => status = 'Captured: $output');
    } catch (e) {
      setState(() => status = e.toString());
    }
  }

  Future<void> _thumbnail() async {
    setState(() => status = 'Creating thumbnail...');
    try {
      final output = await service.createThumbnail(
        mediaLocation: widget.mediaLocation,
        columns: columns,
        rows: rows,
      );
      setState(() => status = 'Created: $output');
    } catch (e) {
      setState(() => status = e.toString());
    }
  }

  Future<void> _captureSequence() async {
    setState(() => status = 'Capturing consecutive frames...');
    try {
      final outputs = await service.captureConsecutive(
        mediaLocation: widget.mediaLocation,
        start: widget.position,
        interval: Duration(seconds: sequenceInterval),
        count: sequenceCount,
      );
      setState(
        () => status =
            'Captured ${outputs.length} frames; first: ${outputs.first}',
      );
    } catch (e) {
      setState(() => status = e.toString());
    }
  }

  Future<void> _toggleRecording() async {
    if (recording) {
      setState(() => status = 'Stopping recording...');
      await service.stopRecording();
      setState(() {
        recording = false;
        status = 'Recording saved: $recordingOutput';
      });
      return;
    }
    setState(() => status = 'Starting recording...');
    try {
      final output = await service.startRecording(
        mediaLocation: widget.mediaLocation,
      );
      setState(() {
        recording = true;
        recordingOutput = output;
        status = 'Recording: $output';
      });
    } catch (e) {
      setState(() => status = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Video Capture / Thumbnail / Recorder'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton.icon(
              onPressed: _captureFrame,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Capture current frame'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: columns,
                    items: const [
                      DropdownMenuItem(value: 3, child: Text('3 columns')),
                      DropdownMenuItem(value: 4, child: Text('4 columns')),
                      DropdownMenuItem(value: 5, child: Text('5 columns')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => columns = value);
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: 'Columns',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: rows,
                    items: const [
                      DropdownMenuItem(value: 3, child: Text('3 rows')),
                      DropdownMenuItem(value: 4, child: Text('4 rows')),
                      DropdownMenuItem(value: 5, child: Text('5 rows')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => rows = value);
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: 'Rows',
                    ),
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _thumbnail,
              icon: const Icon(Icons.grid_view),
              label: const Text('Create thumbnail sheet'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Sequence count',
                    ),
                    onChanged: (value) =>
                        sequenceCount = int.tryParse(value) ?? 10,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Interval seconds',
                    ),
                    onChanged: (value) =>
                        sequenceInterval = int.tryParse(value) ?? 5,
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _captureSequence,
              icon: const Icon(Icons.photo_library),
              label: const Text('Capture consecutive frames'),
            ),
            const Divider(),
            ElevatedButton.icon(
              onPressed: _toggleRecording,
              icon: Icon(
                recording ? Icons.stop : Icons.fiber_manual_record,
              ),
              label: Text(recording ? 'Stop recorder' : 'Start recorder'),
            ),
            if (status.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(status),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
