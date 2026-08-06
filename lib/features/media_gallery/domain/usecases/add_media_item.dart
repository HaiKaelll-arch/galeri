import '../../../../core/usecases/usecase.dart';
import '../../../media/domain/entities/media_item.dart';
import '../../../media/domain/entities/media_metadata.dart';
import '../../../media/domain/repositories/media_repository.dart';

class AddMediaParams {
  final MediaItem item;
  final MediaMetadata metadata;
  AddMediaParams(this.item, this.metadata);
}

/// AddMediaItemUseCase: UseCase untuk mengimpor dan menyimpan media baru
class AddMediaItemUseCase implements UseCase<void, AddMediaParams> {
  final MediaRepository repository;
  AddMediaItemUseCase(this.repository);

  @override
  Future<void> call(AddMediaParams params) {
    return repository.addMediaItem(params.item, params.metadata);
  }
}
