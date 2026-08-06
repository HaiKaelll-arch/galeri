import '../utils/motion_photo_parser.dart';

/// MotionPhotoService: Service parser container video Motion Photo
class MotionPhotoService {
  Future<String?> extractMotionVideo(String photoPath, String id) {
    return MotionPhotoParser.extractMotionVideo(photoPath, id);
  }
}
