import '../../../../core/usecases/usecase.dart';
import '../../../media/domain/repositories/media_repository.dart';

/// DeletePermanentlyUseCase: UseCase untuk menghapus file secara permanen dari disk
class DeletePermanentlyUseCase implements UseCase<void, String> {
  final MediaRepository repository;
  DeletePermanentlyUseCase(this.repository);

  @override
  Future<void> call(String id) {
    return repository.deletePermanently(id);
  }
}
