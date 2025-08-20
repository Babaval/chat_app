import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart'; // for kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class UserImagePicker extends StatefulWidget {
  const UserImagePicker({
    super.key,
    required this.onPickImage,
  });

  final void Function({File? pickedImageFile, Uint8List? pickedImageBytes}) onPickImage;

  @override
  State<UserImagePicker> createState() => _UserImagePickerState();
}

class _UserImagePickerState extends State<UserImagePicker> {
  File? _pickedImageFile;
  Uint8List? _pickedImageBytes;

  void _pickImage() async {
    final pickedImage = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
      maxWidth: 150,
    );

    if (pickedImage == null) return;

    if (kIsWeb) {
      final imageBytes = await pickedImage.readAsBytes();
      setState(() {
        _pickedImageBytes = imageBytes;
      });
      widget.onPickImage(pickedImageBytes: imageBytes);
    } else {
      final file = File(pickedImage.path);
      setState(() {
        _pickedImageFile = file;
      });
      widget.onPickImage(pickedImageFile: file);
    }
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;

    if (kIsWeb && _pickedImageBytes != null) {
      imageProvider = MemoryImage(_pickedImageBytes!);
    } else if (!kIsWeb && _pickedImageFile != null) {
      imageProvider = FileImage(_pickedImageFile!);
    }

    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundColor: Colors.grey,
          backgroundImage: imageProvider,
        ),
        TextButton.icon(
          onPressed: _pickImage,
          icon: const Icon(Icons.image),
          label: Text(
            'Add Image',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
