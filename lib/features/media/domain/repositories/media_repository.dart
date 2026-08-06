import '../entities/media_item.dart';
import '../entities/media_metadata.dart';

abstract class MediaRepository {
  Future<List<MediaItem>> getActiveMediaItems();
  Future<List<MediaItem>> getFavoriteMediaItems();
  Future<List<MediaItem>> getTrashedMediaItems();
  Future<MediaMetadata?> getMediaMetadata(String mediaId);
  Future<void> addMediaItem(MediaItem item, MediaMetadata metadata);
  Future<void> toggleFavorite(String id, bool isFavorite);
  Future<void> softDeleteMedia(String id);
  Future<void> restoreMedia(String id);
  Future<void> deletePermanently(String id);
  Future<List<MediaItem>> searchMedia(String query);
  Future<void> bulkSoftDelete(List<String> ids);
  Future<void> bulkToggleFavorite(List<String> ids, bool isFavorite);
}
