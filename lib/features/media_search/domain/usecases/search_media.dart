import '../../../../core/usecases/usecase.dart';
import '../../../media/domain/entities/media_item.dart';
import '../../../media/domain/repositories/media_repository.dart';

/// SearchMediaUseCase: UseCase untuk melakukan pencarian instan pada SQLite DB
class SearchMediaUseCase implements UseCase<List<MediaItem>, String> {
  final MediaRepository repository;
  SearchMediaUseCase(this.repository);

  @override
  Future<List<MediaItem>> call(String query) {
    return repository.searchMedia(query);
  }
}
