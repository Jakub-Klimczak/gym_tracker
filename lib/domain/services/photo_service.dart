import 'dart:typed_data';

abstract interface class PhotoService {
  Future<Uint8List?> pickPhoto();
}
