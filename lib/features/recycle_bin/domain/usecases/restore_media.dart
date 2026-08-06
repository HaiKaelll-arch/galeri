import '../../../../core/usecases/usecase.dart';
import '../../../media/domain/repositories/media_repository.dart';

/// RestoreMediaUseCase: UseCase untuk memulihkan file dari Recycle Bin
class RestoreMediaUseCase implements UseCase<void, String> {
  final MediaRepository repository;
  RestoreMediaUseCase(this.repository);

  @override
  Future<void> call(String id) {
    return repository.restoreMedia(id);
  }
}
