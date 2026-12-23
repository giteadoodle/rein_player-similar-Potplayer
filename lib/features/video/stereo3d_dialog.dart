import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/video/stereo3d_service.dart';

class Stereo3DDialog extends StatefulWidget {
  final String mediaLocation;
  final Future<void> Function(Stereo3DProfile profile)? onApply;

  const Stereo3DDialog({
    super.key,
    required this.mediaLocation,
    this.onApply,
  });

  @override
  State<Stereo3DDialog> createState() => _Stereo3DDialogState();
}

class _Stereo3DDialogState extends State<Stereo3DDialog> {
  StereoInputFormat input = StereoInputFormat.sbsHalfLeftRight;
  StereoOutputFormat output = StereoOutputFormat.sbsFull;
  bool swapEyes = false;
  bool preserveResolution = true;
  bool working = false;
  String status = '';

  Stereo3DProfile get profile => Stereo3DProfile(
        input: input,
        output: output,
        swapEyes: swapEyes,
        preserveResolution: preserveResolution,
      );

  Future<void> _inspect() async {
    setState(() {
      working = true;
      status = 'Inspecting MVC metadata...';
    });
    try {
      final result = await profile.inspectMvc(
        widget.mediaLocation,
      );
      setState(() {
        working = false;
        status = result ??
            'No MVC/multiview metadata detected. Format may still be standard SBS/TAB.';
      });
    } catch (e) {
      setState(() {
        working = false;
        status = e.toString();
      });
    }
  }

  Future<void> _apply() async {
    setState(() {
      working = true;
      status = 'Applying 3D filter...';
    });
    try {
      await widget.onApply?.call(profile);
      if (!mounted) return;
      setState(() {
        working = false;
        status = '3D profile applied';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        working = false;
        status = e.toString();
      });
    }
  }

  Future<void> _transcode() async {
    final save = await FilePicker.platform.saveFile(
      dialogTitle: 'Save 3D video',
      fileName: 'reinplayer-3d.mkv',
      type: FileType.custom,
      allowedExtensions: const ['mkv', 'mp4'],
    );
    if (save == null) return;
    setState(() {
      working = true;
      status = 'Transcoding 3D video...';
    });
    try {
      final result = await profile.transcode(
        input: widget.mediaLocation,
        output: save,
      );
      if (!mounted) return;
      setState(() {
        working = false;
        status = result?.exitCode == 0
            ? '3D video saved: $save'
            : 'FFmpeg failed: ${result?.stderr}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        working = false;
        status = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Stereo 3D / MVC Compatibility'),
      content: SizedBox(
        width: 620,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<StereoInputFormat>(
                value: input,
                items: const [
                  DropdownMenuItem(
                    value: StereoInputFormat.sbsLeftRight,
                    child: Text('SBS full left/right'),
                  ),
                  DropdownMenuItem(
                    value: StereoInputFormat.sbsRightLeft,
                    child: Text('SBS full right/left'),
                  ),
                  DropdownMenuItem(
                    value: StereoInputFormat.sbsHalfLeftRight,
                    child: Text('SBS half left/right'),
                  ),
                  DropdownMenuItem(
                    value: StereoInputFormat.sbsHalfRightLeft,
                    child: Text('SBS half right/left'),
                  ),
                  DropdownMenuItem(
                    value: StereoInputFormat.tabLeftRight,
                    child: Text('TAB full left/right'),
                  ),
                  DropdownMenuItem(
                    value: StereoInputFormat.tabRightLeft,
                    child: Text('TAB full right/left'),
                  ),
                  DropdownMenuItem(
                    value: StereoInputFormat.tabHalfLeftRight,
                    child: Text('TAB half left/right'),
                  ),
                  DropdownMenuItem(
                    value: StereoInputFormat.tabHalfRightLeft,
                    child: Text('TAB half right/left'),
                  ),
                  DropdownMenuItem(
                    value: StereoInputFormat.interleavedRowsLeftRight,
                    child: Text('Interleaved rows left/right'),
                  ),
                  DropdownMenuItem(
                    value: StereoInputFormat.interleavedColumnsLeftRight,
                    child: Text('Interleaved columns left/right'),
                  ),
                  DropdownMenuItem(
                    value: StereoInputFormat.alternatingLeftRight,
                    child: Text('Alternating frames left/right'),
                  ),
                  DropdownMenuItem(
                    value: StereoInputFormat.checkerboardLeftRight,
                    child: Text('Checkerboard left/right'),
                  ),
                  DropdownMenuItem(
                    value: StereoInputFormat.framePack,
                    child: Text('HDMI frame pack'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => input = value);
                },
                decoration: const InputDecoration(labelText: 'Input format'),
              ),
              DropdownButtonFormField<StereoOutputFormat>(
                value: output,
                items: const [
                  DropdownMenuItem(
                    value: StereoOutputFormat.monoLeft,
                    child: Text('2D left view'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.monoRight,
                    child: Text('2D right view'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.sbsFull,
                    child: Text('SBS full'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.sbsHalf,
                    child: Text('SBS half'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.tabFull,
                    child: Text('TAB full'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.tabHalf,
                    child: Text('TAB half'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.anaglyphRedCyan,
                    child: Text('Anaglyph red/cyan'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.anaglyphRedBlueGray,
                    child: Text('Anaglyph red/blue gray'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.anaglyphGreenMagenta,
                    child: Text('Anaglyph green/magenta'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.anaglyphYellowBlue,
                    child: Text('Anaglyph yellow/blue'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.interleavedRows,
                    child: Text('Interleaved rows'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.interleavedColumns,
                    child: Text('Interleaved columns'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.checkerboard,
                    child: Text('Checkerboard'),
                  ),
                  DropdownMenuItem(
                    value: StereoOutputFormat.hdmiFramePack,
                    child: Text('HDMI frame pack'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => output = value);
                },
                decoration: const InputDecoration(labelText: 'Output format'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Swap left/right'),
                value: swapEyes,
                onChanged: (value) => setState(() => swapEyes = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Preserve resolution where possible'),
                value: preserveResolution,
                onChanged: (value) =>
                    setState(() => preserveResolution = value),
              ),
              if (working) const LinearProgressIndicator(),
              if (status.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(status),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Close'),
        ),
        OutlinedButton(
          onPressed: working ? null : _inspect,
          child: const Text('Inspect MVC'),
        ),
        OutlinedButton(
          onPressed: working ? null : _apply,
          child: const Text('Apply live'),
        ),
        ElevatedButton(
          onPressed: working ? null : _transcode,
          child: const Text('Transcode'),
        ),
      ],
    );
  }
}
