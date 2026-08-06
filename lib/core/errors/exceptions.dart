/// Exceptions: Kelas pengecualian custom untuk penanganan kegagalan internal
class DatabaseException implements Exception {
  final String message;
  DatabaseException(this.message);
}

class FileStorageException implements Exception {
  final String message;
  FileStorageException(this.message);
}

class ParsingException implements Exception {
  final String message;
  ParsingException(this.message);
}
