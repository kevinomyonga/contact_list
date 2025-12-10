import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

Future<String?> pickAndSaveImage() async {
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(source: ImageSource.gallery);

  if (pickedFile != null) {
    final imageFile = File(pickedFile.path);
    // Get the directory where we can store app files
    final directory = await getApplicationDocumentsDirectory();

    // Create a unique filename
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.png';
    final newPath = join(directory.path, fileName);

    // Copy the file to the new persistent location
    final savedImage = await imageFile.copy(newPath);

    return savedImage.path;
  }
  return null;
}
