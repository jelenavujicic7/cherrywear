import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

export '../../services/my_app_functions.dart'
    show PictureAction, imagePickerDialog;

class PickImageWidget extends StatelessWidget {
  const PickImageWidget({super.key, this.pickedImage, required this.function});

  final XFile? pickedImage;
  final VoidCallback function;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return SizedBox.square(
      dimension: MediaQuery.sizeOf(context).width.clamp(320, 480) * 0.3,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsets.all(6.0),
            child: ClipRRect(
              borderRadius: radius,
              child: pickedImage == null
                  ? Container(
                      decoration: BoxDecoration(
                        border: Border.all(),
                        borderRadius: radius,
                      ),
                    )
                  : kIsWeb
                  ? Image.network(
                      pickedImage!.path,
                      fit: BoxFit.fill,
                      errorBuilder: _imageError,
                    )
                  : Image.file(
                      File(pickedImage!.path),
                      fit: BoxFit.fill,
                      errorBuilder: _imageError,
                    ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Material(
              color: Colors.lightBlue,
              borderRadius: BorderRadius.circular(12),
              child: Tooltip(
                message: 'Izaberi profilnu sliku',
                child: InkWell(
                  onTap: () {
                    function();
                  },
                  splashColor: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(6.0),
                    child: Icon(
                      Icons.add_shopping_cart_outlined,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _imageError(
    BuildContext context,
    Object error,
    StackTrace? stack,
  ) {
    return const Icon(Icons.broken_image_outlined);
  }
}
