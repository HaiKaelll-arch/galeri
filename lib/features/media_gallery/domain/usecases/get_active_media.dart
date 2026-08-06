import '../../../../core/usecases/usecase.dart';
import '../../../media/domain/entities/media_item.dart';
import '../../../media/domain/repositories/media_repository.dart';

/// GetActiveMediaUseCase: UseCase untuk mengambil daftar media aktif
class GetActiveMediaUseCase implements UseCase<List<MediaItem>, NoParams> {
  final MediaRepository repository;
  GetActiveMediaUseCase(this.repository);

  @override
  Future<List<MediaItem>> call(NoParams params) {
    return repository.getActiveMediaItems();
  }
}
