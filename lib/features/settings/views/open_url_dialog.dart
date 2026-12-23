import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rein_player/common/widgets/rp_snackbar.dart';
import 'package:rein_player/features/playback/controller/controls_controller.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class OpenUrlDialog {
  static Future<void> show(BuildContext context) async {
    final urlController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var isOpening = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: RpColors.gray_900,
          title: const Text(
            'Open URL',
            style: TextStyle(color: RpColors.white),
          ),
          content: SizedBox(
            width: 420,
            child: Form(
              key: formKey,
              child: TextFormField(
                controller: urlController,
                autofocus: true,
                keyboardType: TextInputType.url,
                style: const TextStyle(color: RpColors.white),
                decoration: const InputDecoration(
                  labelText: 'Media URL',
                  hintText: 'https://example.com/video.mp4',
                  labelStyle: TextStyle(color: RpColors.white_300),
                ),
                validator: (value) {
                  final uri = Uri.tryParse(value?.trim() ?? '');
                  if (uri == null || uri.scheme.isEmpty) {
                    return 'Enter a URL with a scheme, such as https://.';
                  }
                  if (uri.hasAuthority && uri.host.isEmpty) {
                    return 'The URL host is invalid.';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => submit(
                  context,
                  formKey,
                  urlController,
                  () => isOpening,
                  (value) => isOpening = value,
                  setState,
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isOpening ? null : () => Navigator.pop(context),
              child: Text(
                LocaleKeys.cancel.tr,
                style: const TextStyle(color: RpColors.white_300),
              ),
            ),
            ElevatedButton(
              onPressed: isOpening
                  ? null
                  : () => submit(
                        context,
                        formKey,
                        urlController,
                        () => isOpening,
                        (value) => isOpening = value,
                        setState,
                      ),
              child: const Text('Open'),
            ),
          ],
        ),
      ),
    );
    urlController.dispose();
  }

  static Future<void> submit(
    BuildContext context,
    GlobalKey<FormState> formKey,
    TextEditingController urlController,
    bool Function() getIsOpening,
    void Function(bool) setIsOpening,
    StateSetter setState,
  ) async {
    if (getIsOpening() || !formKey.currentState!.validate()) return;
    setIsOpening(true);
    setState(() {});
    try {
      await ControlsController.to.openUrl(urlController.text.trim());
      if (context.mounted) Navigator.pop(context);
    } catch (error) {
      RpSnackbar.error(message: 'Could not open URL: $error');
      setIsOpening(false);
      if (context.mounted) setState(() {});
    }
  }
}
