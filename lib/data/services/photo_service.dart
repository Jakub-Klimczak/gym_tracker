import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import '../../domain/services/photo_service.dart';

class GalleryPhotoService implements PhotoService {
  @override
  Future<Uint8List?> pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      imageQuality: 60,
    );
    return file?.readAsBytes();
  }
}
