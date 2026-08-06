import 'package:sqflite/sqflite.dart';
import '../../../../core/database/sqlite_helper.dart';
import '../domain/entities/album.dart';

class AlbumRepository {
  Future<List<Album>> getAlbums() async {
    final db = await SqliteHelper.database;
    final maps = await db.rawQuery('''
      SELECT a.*, COUNT(am.media_id) as count,
      (SELECT i.file_path FROM album_media am2 
       JOIN media_items i ON am2.media_id = i.id 
       WHERE am2.album_id = a.id AND i.is_trashed = 0 
       ORDER BY am2.added_at DESC LIMIT 1) as cover_path
      FROM albums a
      LEFT JOIN album_media am ON a.id = am.album_id
      GROUP BY a.id
      ORDER BY a.created_at DESC
    ''');

    final albums = maps.map((m) {
      return Album(
        id: m['id'] as String,
        name: m['name'] as String,
        category: (m['category'] as String?) ?? 'custom',
        coverPath: (m['cover_path'] as String?) ?? (m['cover_path_orig'] as String?),
        coverPaths: const [],
        count: (m['count'] as int?) ?? 0,
        createdAt: DateTime.parse(m['created_at'] as String),
      );
    }).toList();

    for (int i = 0; i < albums.length; i++) {
      final paths = await _getTop4CoverPaths(albums[i].id);
      albums[i] = albums[i].copyWith(coverPaths: paths);
    }

    return albums;
  }

  Future<List<String>> _getTop4CoverPaths(String albumId) async {
    final db = await SqliteHelper.database;
    final maps = await db.rawQuery('''
      SELECT i.file_path 
      FROM album_media am 
      JOIN media_items i ON am.media_id = i.id 
      WHERE am.album_id = ? AND i.is_trashed = 0 
      ORDER BY am.added_at DESC LIMIT 4
    ''', [albumId]);
    return maps.map((m) => m['file_path'] as String).toList();
  }

  Future<void> createAlbum(String name, {String category = 'custom', String? coverPath}) async {
    final db = await SqliteHelper.database;
    final now = DateTime.now();
    final id = 'album_${now.millisecondsSinceEpoch}';

    await db.insert('albums', {
      'id': id,
      'name': name,
      'category': category,
      'cover_path': coverPath,
      'created_at': now.toIso8601String(),
    });
  }

  Future<void> addMediaToAlbum(String albumId, List<String> mediaIds) async {
    final db = await SqliteHelper.database;
    final now = DateTime.now().toIso8601String();
    final batch = db.batch();

    for (final mediaId in mediaIds) {
      batch.insert(
        'album_media',
        {
          'album_id': albumId,
          'media_id': mediaId,
          'added_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> removeMediaFromAlbum(String albumId, String mediaId) async {
    final db = await SqliteHelper.database;
    await db.delete(
      'album_media',
      where: 'album_id = ? AND media_id = ?',
      whereArgs: [albumId, mediaId],
    );
  }

  Future<void> deleteAlbum(String albumId) async {
    final db = await SqliteHelper.database;
    await db.delete('albums', where: 'id = ?', whereArgs: [albumId]);
  }

  Future<List<String>> getMediaIdsForAlbum(String albumId) async {
    final db = await SqliteHelper.database;
    final maps = await db.query(
      'album_media',
      columns: ['media_id'],
      where: 'album_id = ?',
      whereArgs: [albumId],
      orderBy: 'added_at DESC',
    );
    return maps.map((m) => m['media_id'] as String).toList();
  }
}
