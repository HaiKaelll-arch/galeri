import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

abstract class LocalStorageManager {
  Future<String> saveMediaFile(String sourcePath, String mediaId);
  Future<String?> generateThumbnail(String physicalPath, String mediaId);
  Future<void> deletePhysicalFile(String path);
  Future<bool> fileExists(String path);
  Future<int> getFileSize(String path);
  Future<Map<String, int>> getImageDimensions(String path);
}

class LocalStorageManagerImpl implements LocalStorageManager {
  @override
  Future<String> saveMediaFile(String sourcePath, String mediaId) async {
    if (kIsWeb) {
      // In Web, sourcePath is a Blob URL or virtual path
      return sourcePath;
    }

    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      return sourcePath;
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final mediaFolder = Directory(p.join(docsDir.path, 'media_storage'));
    if (!await mediaFolder.exists()) {
      await mediaFolder.create(recursive: true);
    }

    final extension = p.extension(sourcePath);
    final targetPath = p.join(mediaFolder.path, '$mediaId$extension');
    await sourceFile.copy(targetPath);

    return targetPath;
  }

  @override
  Future<String?> generateThumbnail(String physicalPath, String mediaId) async {
    if (kIsWeb) return null;

    try {
      final file = File(physicalPath);
      if (!await file.exists()) return null;

      final tempDir = await getTemporaryDirectory();
      final thumbFolder = Directory(p.join(tempDir.path, 'thumbnails'));
      if (!await thumbFolder.exists()) {
        await thumbFolder.create(recursive: true);
      }

      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return null;

      // Resize thumbnail preserving aspect ratio (max dimension 360px)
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
      debugPrint('Error generating thumbnail: $e');
      return null;
    }
  }

  @override
  Future<void> deletePhysicalFile(String path) async {
    if (kIsWeb) return;

    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting physical file at $path: $e');
    }
  }

  @override
  Future<bool> fileExists(String path) async {
    if (kIsWeb) return true;
    return await File(path).exists();
  }

  @override
  Future<int> getFileSize(String path) async {
    if (kIsWeb) return 0;
    try {
      final file = File(path);
      if (await file.exists()) {
        return await file.length();
      }
    } catch (_) {}
    return 0;
  }

  @override
  Future<Map<String, int>> getImageDimensions(String path) async {
    if (kIsWeb) return {'width': 1080, 'height': 1080};

    try {
      final file = File(path);
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        final image = img.decodeImage(bytes);
        if (image != null) {
          return {'width': image.width, 'height': image.height};
        }
      }
    } catch (_) {}

    return {'width': 1080, 'height': 1080};
  }
}
