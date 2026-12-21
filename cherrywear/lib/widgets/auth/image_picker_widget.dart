import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/my_app_functions.dart';
export '../../services/my_app_functions.dart'
    show PictureAction, imagePickerDialog;

class PickImageWidget extends StatelessWidget {
  const PickImageWidget({
    super.key,
    this.pickedImage,
    this.imageUrl,
    required this.onChanged,
  });
  final String? imageUrl;

  final Uint8List? pickedImage;
  final ValueChanged<Uint8List?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final action = await imagePickerDialog(context);
    if (!context.mounted || action == null) return;
    if (action == PictureAction.remove) {
      onChanged(null);
      return;
    }
    try {
      final file = await ImagePicker().pickImage(
        source: action == PictureAction.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await thumbnail(await file.readAsBytes());
      if (context.mounted) onChanged(bytes);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Izbor slike nije uspeo. Proverite dozvole ili izaberite drugu sliku.',
          ),
        ),
      );
    }
  }

  static Future<Uint8List> thumbnail(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 256,
      targetHeight: null,
      allowUpscaling: false,
    );
    try {
      final image = (await codec.getNextFrame()).image;
      try {
        final side = image.width < image.height ? image.width : image.height;
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawImage(
          image,
          Offset((side - image.width) / 2, (side - image.height) / 2),
          Paint(),
        );
        final picture = recorder.endRecording();
        final square = await picture.toImage(side, side);
        picture.dispose();
        try {
          final data = await square.toByteData(format: ui.ImageByteFormat.png);
          return data!.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );
        } finally {
          square.dispose();
        }
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Tooltip(
      message: 'Izaberi profilnu sliku',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _pick(context),
        child: Stack(
          children: [
            CircleAvatar(
              radius: 52,
              backgroundColor: colors.primary.withValues(alpha: 0.09),
              backgroundImage: imageUrl != null
                  ? NetworkImage(imageUrl!)
                  : pickedImage == null
                  ? null
                  : MemoryImage(pickedImage!),
              child: pickedImage == null && imageUrl == null
                  ? Icon(Icons.person_outline, size: 48, color: colors.primary)
                  : null,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: CircleAvatar(
                radius: 17,
                backgroundColor: colors.primary,
                child: Icon(
                  Icons.camera_alt_outlined,
                  size: 19,
                  color: colors.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
