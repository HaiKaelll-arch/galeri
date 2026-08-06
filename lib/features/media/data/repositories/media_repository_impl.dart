import '../../../../core/storage/local_storage_manager.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/media_metadata.dart';
import '../../domain/repositories/media_repository.dart';
import '../datasources/media_local_datasource.dart';
import '../models/media_item_model.dart';
import '../models/media_metadata_model.dart';

class MediaRepositoryImpl implements MediaRepository {
  final MediaLocalDataSource localDataSource;
  final LocalStorageManager localStorageManager;

  MediaRepositoryImpl({
    required this.localDataSource,
    required this.localStorageManager,
  });

  @override
  Future<List<MediaItem>> getActiveMediaItems() async {
    return await localDataSource.getActiveMedia();
  }

  @override
  Future<List<MediaItem>> getFavoriteMediaItems() async {
    return await localDataSource.getFavorites();
  }

  @override
  Future<List<MediaItem>> getTrashedMediaItems() async {
    return await localDataSource.getTrashedMedia();
  }

  @override
  Future<MediaMetadata?> getMediaMetadata(String mediaId) async {
    return await localDataSource.getMetadata(mediaId);
  }

  @override
  Future<void> addMediaItem(MediaItem item, MediaMetadata metadata) async {
    // 1. Copy physical media file to persistent Local Storage
    final persistentFilePath = await localStorageManager.saveMediaFile(
      item.filePath,
      item.id,
    );

    // 2. Generate and cache low-res thumbnail
    final thumbnailPath = await localStorageManager.generateThumbnail(
      persistentFilePath,
      item.id,
    );

    // 3. Update MediaItem entity with persistent paths
    final updatedItem = item.copyWith(
      filePath: persistentFilePath,
      thumbnailPath: thumbnailPath,
    );

    // 4. Save metadata record to SQLite DB
    await localDataSource.insertMedia(
      MediaItemModel.fromEntity(updatedItem),
      MediaMetadataModel.fromEntity(metadata),
    );
  }

  @override
  Future<void> toggleFavorite(String id, bool isFavorite) async {
    await localDataSource.updateFavorite(id, isFavorite);
  }

  @override
  Future<void> softDeleteMedia(String id) async {
    await localDataSource.softDelete(id);
  }

  @override
  Future<void> restoreMedia(String id) async {
    await localDataSource.restore(id);
  }

  @override
  Future<void> deletePermanently(String id) async {
    // 1. Look up item path from SQLite DB before purging
    final activeItems = await localDataSource.getTrashedMedia();
    final itemMatches = activeItems.where((i) => i.id == id);

    if (itemMatches.isNotEmpty) {
      final item = itemMatches.first;
      // 2. Delete physical media file from Local Storage
      await localStorageManager.deletePhysicalFile(item.filePath);
      if (item.thumbnailPath != null) {
        await localStorageManager.deletePhysicalFile(item.thumbnailPath!);
      }
    }

    // 3. Purge record from SQLite DB
    await localDataSource.deletePermanently(id);
  }

  @override
  Future<List<MediaItem>> searchMedia(String query) async {
    return await localDataSource.searchMedia(query);
  }

  @override
  Future<void> bulkSoftDelete(List<String> ids) async {
    await localDataSource.bulkSoftDelete(ids);
  }

  @override
  Future<void> bulkToggleFavorite(List<String> ids, bool isFavorite) async {
    await localDataSource.bulkUpdateFavorite(ids, isFavorite);
  }
}
