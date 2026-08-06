import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class SqliteHelper {
  static const String _dbName = 'galeri_media_premium.db';
  static const int dbVersion = 3; // Version 3 for Albums & Description Support

  static Database? _database;

  /// Override path used in unit tests (e.g. ':memory:' for in-memory DB)
  static String? _testPath;
  static void setTestPath(String path) {
    _testPath = path;
    _database = null; // Force re-init with new path
  }

  static Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    } else if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    String path;
    if (_testPath != null) {
      path = _testPath!;
    } else if (kIsWeb) {
      path = _dbName;
    } else {
      final documentsDirectory = await getApplicationDocumentsDirectory();
      path = p.join(documentsDirectory.path, _dbName);
    }

    return await openDatabase(
      path,
      version: dbVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> _onCreate(Database db, int version) async {
    // 1. TABEL MEDIA_ITEMS (Metadata Utama & Path File Storage)
    await db.execute('''
      CREATE TABLE media_items (
        id TEXT PRIMARY KEY,
        file_path TEXT NOT NULL,
        thumbnail_path TEXT,
        file_name TEXT NOT NULL,
        media_type TEXT NOT NULL,
        mime_type TEXT NOT NULL,
        file_size INTEGER NOT NULL,
        duration INTEGER DEFAULT 0,
        width INTEGER NOT NULL,
        height INTEGER NOT NULL,
        is_favorite INTEGER DEFAULT 0,
        is_trashed INTEGER DEFAULT 0,
        trashed_at TEXT,
        description TEXT DEFAULT '',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // 2. TABEL MEDIA_METADATA (EXIF & Koordinat GPS)
    await db.execute('''
      CREATE TABLE media_metadata (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        media_id TEXT NOT NULL UNIQUE,
        day_name TEXT NOT NULL,
        date_formatted TEXT NOT NULL,
        time_formatted TEXT NOT NULL,
        latitude REAL,
        longitude REAL,
        address TEXT,
        city TEXT,
        province TEXT,
        camera_make TEXT,
        camera_model TEXT,
        FOREIGN KEY (media_id) REFERENCES media_items (id) ON DELETE CASCADE
      )
    ''');

    // 3. TABEL MEDIA_TAGS (Migration Feature v2)
    await db.execute('''
      CREATE TABLE media_tags (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tag_name TEXT NOT NULL UNIQUE,
        color_hex TEXT DEFAULT '#635BFF'
      )
    ''');

    // 4. TABEL ALBUMS (Custom Albums & People/Pets/Places Collections)
    await db.execute('''
      CREATE TABLE albums (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT DEFAULT 'custom',
        cover_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // 5. TABEL ALBUM_MEDIA (Junction Table Many-to-Many)
    await db.execute('''
      CREATE TABLE album_media (
        album_id TEXT NOT NULL,
        media_id TEXT NOT NULL,
        added_at TEXT NOT NULL,
        PRIMARY KEY (album_id, media_id),
        FOREIGN KEY (album_id) REFERENCES albums (id) ON DELETE CASCADE,
        FOREIGN KEY (media_id) REFERENCES media_items (id) ON DELETE CASCADE
      )
    ''');

    // INDEXES FOR HIGH PERFORMANCE (< 200ms Target)
    await db.execute('CREATE INDEX idx_media_trashed ON media_items(is_trashed)');
    await db.execute('CREATE INDEX idx_media_favorite ON media_items(is_favorite)');
    await db.execute('CREATE INDEX idx_media_created ON media_items(created_at DESC)');
    await db.execute('CREATE INDEX idx_album_media ON album_media(album_id)');
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    debugPrint('Database Migrating from Version $oldVersion to $newVersion');
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS media_tags (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          tag_name TEXT NOT NULL UNIQUE,
          color_hex TEXT DEFAULT '#635BFF'
        )
      ''');
    }
    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE media_items ADD COLUMN description TEXT DEFAULT ""');
      } catch (_) {}
      await db.execute('''
        CREATE TABLE IF NOT EXISTS albums (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          category TEXT DEFAULT 'custom',
          cover_path TEXT,
          created_at TEXT NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS album_media (
          album_id TEXT NOT NULL,
          media_id TEXT NOT NULL,
          added_at TEXT NOT NULL,
          PRIMARY KEY (album_id, media_id),
          FOREIGN KEY (album_id) REFERENCES albums (id) ON DELETE CASCADE,
          FOREIGN KEY (media_id) REFERENCES media_items (id) ON DELETE CASCADE
        )
      ''');
    }
  }

  static Future<void> closeDatabase() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
