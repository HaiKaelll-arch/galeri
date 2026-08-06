import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class MotionPhotoParser {
  /// Attempts to extract embedded MP4 video stream from Motion Photo JPEG container.
  /// If fails, returns null gracefully without throwing an exception.
  static Future<String?> extractMotionVideo(String photoPath, String mediaId) async {
    if (kIsWeb) return null;

    try {
      final file = File(photoPath);
      if (!await file.exists()) return null;

      final bytes = await file.readAsBytes();

      // Search for ftyp / mp4 marker (e.g. 0x00 0x00 0x00 ... ftypisom or ftypmp42)
      // MP4 files start with ftyp box signature: [102, 116, 121, 112]
      final ftypBytes = [102, 116, 121, 112];
      int videoStartIndex = -1;

      for (int i = 0; i < bytes.length - 8; i++) {
        if (bytes[i] == ftypBytes[0] &&
            bytes[i + 1] == ftypBytes[1] &&
            bytes[i + 2] == ftypBytes[2] &&
            bytes[i + 3] == ftypBytes[3]) {
          // Found ftyp box header (4 bytes offset back for size)
          videoStartIndex = i - 4 >= 0 ? i - 4 : i;
          break;
        }
      }

      if (videoStartIndex != -1) {
        final videoBytes = bytes.sublist(videoStartIndex);
        if (videoBytes.length > 1024) {
          final tempDir = await getTemporaryDirectory();
          final videoPath = p.join(tempDir.path, 'motion_$mediaId.mp4');
          final videoFile = File(videoPath);
          await videoFile.writeAsBytes(videoBytes);
          return videoPath;
        }
      }
    } catch (e) {
      debugPrint('Motion photo parsing exception (fallback to static photo): $e');
    }

    return null;
  }
}
