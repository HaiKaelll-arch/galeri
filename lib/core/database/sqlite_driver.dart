import 'sqlite_helper.dart';

/// SqliteDriver: Driver pembungkus pembukaan koneksi SQLite lintas platform
class SqliteDriver {
  static Future<void> initialize() async {
    await SqliteHelper.database;
  }
}
