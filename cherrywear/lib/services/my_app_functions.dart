import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

enum PictureAction { camera, gallery, remove }

// RegisterScreen expects the selected action as the dialog result.
Future<PictureAction?> imagePickerDialog(BuildContext context) async {
  PictureAction? action;
  await MyAppFunctions.imagePickerDialog(
    context: context,
    cameraFCT: () => action = PictureAction.camera,
    galleryFCT: () => action = PictureAction.gallery,
    removeFCT: () => action = PictureAction.remove,
  );
  return action;
}

class MyAppFunctions {
  static Future<void> imagePickerDialog({
    required BuildContext context,
    required VoidCallback cameraFCT,
    required VoidCallback galleryFCT,
    required VoidCallback removeFCT,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Center(child: Text('Profilna slika')),
        content: SingleChildScrollView(
          child: ListBody(
            children: [
              if (kIsWeb ||
                  ImagePicker().supportsImageSource(ImageSource.camera))
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    cameraFCT();
                  },
                  icon: const Icon(Icons.camera),
                  label: const Text('Kamera'),
                ),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  galleryFCT();
                },
                icon: const Icon(Icons.browse_gallery),
                label: const Text('Galerija'),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  removeFCT();
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Ukloni sliku'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
