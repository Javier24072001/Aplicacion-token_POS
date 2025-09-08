import 'dart:io';
import 'package:image_picker/image_picker.dart';

Future<File?> takePhoto() async {
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(source: ImageSource.camera);

  if (pickedFile != null) {
    return File(pickedFile.path);
  }
  return null;
}
