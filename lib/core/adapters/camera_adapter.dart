import 'package:image_picker/image_picker.dart';

/// CameraAdapter: Wrapper adapter untuk pengaksesan kamera native & galeri
class CameraAdapter {
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> takePhoto() => _picker.pickImage(source: ImageSource.camera);
  Future<XFile?> pickGalleryImage() => _picker.pickImage(source: ImageSource.gallery);
  Future<XFile?> pickVideo() => _picker.pickVideo(source: ImageSource.gallery);
}
