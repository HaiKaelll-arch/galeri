import '../utils/thumbnail_generator.dart';

/// ThumbnailService: Service pembuatan thumbnail terkompresi otomatis
class ThumbnailService {
  Future<String?> generate(String path, String id) {
    return ThumbnailGenerator.generateThumbnail(path, id);
  }
}
