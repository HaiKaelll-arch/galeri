import 'package:equatable/equatable.dart';

/// Failures: Kelas kegagalan domain (Domain Failure Objects)
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

class FileStorageFailure extends Failure {
  const FileStorageFailure(super.message);
}

class MediaParsingFailure extends Failure {
  const MediaParsingFailure(super.message);
}
