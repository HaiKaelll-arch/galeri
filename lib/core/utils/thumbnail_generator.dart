import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ThumbnailGenerator {
  static Future<String?> generateThumbnail(String originalFilePath, String mediaId) async {
    if (kIsWeb) return null; // Web uses blob URLs or original bytes

    try {
      final file = File(originalFilePath);
      if (!await file.exists()) return null;

      final tempDir = await getTemporaryDirectory();
      final thumbFolder = Directory(p.join(tempDir.path, 'thumbnails'));
      if (!await thumbFolder.exists()) {
        await thumbFolder.create(recursive: true);
      }

      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return null;

      // Resize thumbnail to max width/height 360px preserving aspect ratio
      final thumbnail = img.copyResize(
        image,
        width: image.width > image.height ? 360 : null,
        height: image.height >= image.width ? 360 : null,
      );

      final thumbPath = p.join(thumbFolder.path, 'thumb_$mediaId.jpg');
      final thumbFile = File(thumbPath);

      final jpgBytes = img.encodeJpg(thumbnail, quality: 75);
      await thumbFile.writeAsBytes(jpgBytes);

      return thumbPath;
    } catch (e) {
      debugPrint('Thumbnail generation error: $e');
      return null;
    }
  }

  static Future<Map<String, int>> getImageDimensions(String filePath) async {
    try {
      if (kIsWeb) return {'width': 1080, 'height': 1080};
      final file = File(filePath);
      if (!await file.exists()) return {'width': 1080, 'height': 1080};

      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image != null) {
        return {'width': image.width, 'height': image.height};
      }
    } catch (_) {}
    return {'width': 1080, 'height': 1080};
  }
}
