import '../../../../core/database/sqlite_helper.dart';
import '../models/media_item_model.dart';
import '../models/media_metadata_model.dart';

abstract class MediaLocalDataSource {
  Future<List<MediaItemModel>> getActiveMedia();
  Future<List<MediaItemModel>> getFavorites();
  Future<List<MediaItemModel>> getTrashedMedia();
  Future<MediaMetadataModel?> getMetadata(String mediaId);
  Future<void> insertMedia(MediaItemModel item, MediaMetadataModel metadata);
  Future<void> updateFavorite(String id, bool isFavorite);
  Future<void> softDelete(String id);
  Future<void> restore(String id);
  Future<void> deletePermanently(String id);
  Future<List<MediaItemModel>> searchMedia(String query);
  Future<void> bulkSoftDelete(List<String> ids);
  Future<void> bulkUpdateFavorite(List<String> ids, bool isFavorite);
}

class MediaLocalDataSourceImpl implements MediaLocalDataSource {
  @override
  Future<List<MediaItemModel>> getActiveMedia() async {
    final db = await SqliteHelper.database;
    final maps = await db.query(
      'media_items',
      where: 'is_trashed = ?',
      whereArgs: [0],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => MediaItemModel.fromJson(map)).toList();
  }

  @override
  Future<List<MediaItemModel>> getFavorites() async {
    final db = await SqliteHelper.database;
    final maps = await db.query(
      'media_items',
      where: 'is_trashed = ? AND is_favorite = ?',
      whereArgs: [0, 1],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => MediaItemModel.fromJson(map)).toList();
  }

  @override
  Future<List<MediaItemModel>> getTrashedMedia() async {
    final db = await SqliteHelper.database;
    final maps = await db.query(
      'media_items',
      where: 'is_trashed = ?',
      whereArgs: [1],
      orderBy: 'trashed_at DESC',
    );
    return maps.map((map) => MediaItemModel.fromJson(map)).toList();
  }

  @override
  Future<MediaMetadataModel?> getMetadata(String mediaId) async {
    final db = await SqliteHelper.database;
    final maps = await db.query(
      'media_metadata',
      where: 'media_id = ?',
      whereArgs: [mediaId],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return MediaMetadataModel.fromJson(maps.first);
    }
    return null;
  }

  @override
  Future<void> insertMedia(MediaItemModel item, MediaMetadataModel metadata) async {
    final db = await SqliteHelper.database;
    await db.transaction((txn) async {
      await txn.insert('media_items', item.toJson());
      await txn.insert('media_metadata', metadata.toJson());
    });
  }

  @override
  Future<void> updateFavorite(String id, bool isFavorite) async {
    final db = await SqliteHelper.database;
    await db.update(
      'media_items',
      {'is_favorite': isFavorite ? 1 : 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> softDelete(String id) async {
    final db = await SqliteHelper.database;
    final now = DateTime.now().toIso8601String();
    await db.update(
      'media_items',
      {'is_trashed': 1, 'trashed_at': now, 'updated_at': now},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> restore(String id) async {
    final db = await SqliteHelper.database;
    await db.update(
      'media_items',
      {'is_trashed': 0, 'trashed_at': null, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deletePermanently(String id) async {
    final db = await SqliteHelper.database;
    await db.delete('media_items', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<MediaItemModel>> searchMedia(String query) async {
    final db = await SqliteHelper.database;
    final q = '%$query%';
    final sql = '''
      SELECT DISTINCT i.* FROM media_items i
      LEFT JOIN media_metadata m ON i.id = m.media_id
      WHERE i.is_trashed = 0 AND (
        i.file_name LIKE ? OR
        m.address LIKE ? OR
        m.city LIKE ? OR
        m.province LIKE ? OR
        m.camera_make LIKE ? OR
        m.camera_model LIKE ?
      )
      ORDER BY i.created_at DESC
    ''';
    final maps = await db.rawQuery(sql, [q, q, q, q, q, q]);
    return maps.map((map) => MediaItemModel.fromJson(map)).toList();
  }

  @override
  Future<void> bulkSoftDelete(List<String> ids) async {
    final db = await SqliteHelper.database;
    final now = DateTime.now().toIso8601String();
    final batch = db.batch();
    for (final id in ids) {
      batch.update(
        'media_items',
        {'is_trashed': 1, 'trashed_at': now, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> bulkUpdateFavorite(List<String> ids, bool isFavorite) async {
    final db = await SqliteHelper.database;
    final now = DateTime.now().toIso8601String();
    final batch = db.batch();
    for (final id in ids) {
      batch.update(
        'media_items',
        {'is_favorite': isFavorite ? 1 : 0, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
    await batch.commit(noResult: true);
  }
}
