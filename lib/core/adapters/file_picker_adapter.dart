import 'package:file_picker/file_picker.dart';

/// FilePickerAdapter: Wrapper adapter untuk Native File Dialog di Desktop (Windows/macOS/Linux) & Web
class FilePickerAdapter {
  Future<FilePickerResult?> pickMediaFiles() {
    return FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'heic', 'mp4', 'mov', 'mkv'],
    );
  }
}
