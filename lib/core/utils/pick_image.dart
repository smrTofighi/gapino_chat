import 'dart:io';
import 'package:image_picker/image_picker.dart';

Future<File?> pickImageFromGallery() async {
  File? image;
  try {
    // Open the gallery so the user can select an image.
    final pickedImage = await ImagePicker().pickImage(source: ImageSource.gallery);
    
    if (pickedImage != null) {
      image = File(pickedImage.path);
    }
  } catch (e) {
    // Return null if the user cancels or an error occurs.
  }
  return image;
}