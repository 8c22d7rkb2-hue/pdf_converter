import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Optional [DatabaseFactory] override for desktop `flutter test` suites using
/// `databaseFactoryFfi` (keeping `sqflite_common_ffi` strictly inside `test/`).
final libraryDatabaseFactoryOverrideProvider =
    Provider<DatabaseFactory?>((ref) => null);

/// Optional database path override (e.g. `inMemoryDatabasePath` in unit tests).
final libraryDatabasePathOverrideProvider = Provider<String?>((ref) => null);

/// Versioned SQLite database manager for `folders` and `documents`.
class LibraryDatabase {
  LibraryDatabase({
    this.databaseFactoryOverride,
    this.databasePathOverride,
  });

  static const int schemaVersion = 1;
  static const String defaultDatabaseFileName = 'scanbinder_library.db';

  final DatabaseFactory? databaseFactoryOverride;
  final String? databasePathOverride;

  Database? _db;
  Future<Database?>? _openingFuture;
  bool _isBackedBySqlite = false;

  bool get isBackedBySqlite => _isBackedBySqlite;

  /// Opens (or returns cached) SQLite [Database].
  ///
  /// When running in a pure-UI desktop widget test where neither platform
  /// `sqflite` nor [_databaseFactoryOverride] was configured, returns `null`
  /// gracefully so the repository can fall back to an in-memory map without
  /// throwing unhandled async `StateError`s.
  Future<Database?> databaseOrNull() {
    if (_db != null) {
      return Future<Database?>.value(_db);
    }
    return _openingFuture ??= _openInternal();
  }

  Future<Database?> _openInternal() async {
    try {
      final factory = databaseFactoryOverride ?? databaseFactory;
      final resolvedPath = databasePathOverride ??
          p.join(await factory.getDatabasesPath(), defaultDatabaseFileName);

      final db = await factory.openDatabase(
        resolvedPath,
        options: OpenDatabaseOptions(
          version: schemaVersion,
          onConfigure: (Database db) async {
            await db.execute('PRAGMA foreign_keys = ON;');
          },
          onCreate: (Database db, int version) async {
            await _createSchemaV1(db);
          },
        ),
      );
      _db = db;
      _isBackedBySqlite = true;
      return db;
    } on StateError {
      if (databaseFactoryOverride != null) rethrow;
      _isBackedBySqlite = false;
      return null;
    } on MissingPluginException {
      if (databaseFactoryOverride != null) rethrow;
      _isBackedBySqlite = false;
      return null;
    }
  }

  static Future<void> _createSchemaV1(Database db) async {
    await db.execute('''
      CREATE TABLE folders (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        accent_hex TEXT NOT NULL,
        created_at_ms INTEGER NOT NULL,
        updated_at_ms INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE documents (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        file_path TEXT NOT NULL,
        file_size_bytes INTEGER NOT NULL,
        page_count INTEGER NOT NULL,
        source_tool TEXT NOT NULL,
        folder_id TEXT NULL REFERENCES folders(id) ON DELETE SET NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        is_vaulted INTEGER NOT NULL DEFAULT 0,
        is_encrypted INTEGER NOT NULL DEFAULT 0,
        created_at_ms INTEGER NOT NULL,
        last_opened_at_ms INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE INDEX idx_documents_vault_recent
      ON documents(is_vaulted, last_opened_at_ms DESC);
    ''');

    await db.execute('''
      CREATE INDEX idx_documents_folder
      ON documents(folder_id);
    ''');

    await db.execute('''
      CREATE INDEX idx_documents_favorite
      ON documents(is_favorite);
    ''');
  }

  Future<void> close() async {
    final active = _db;
    _db = null;
    _openingFuture = null;
    if (active != null && active.isOpen) {
      await active.close();
    }
  }
}

/// Riverpod provider exposing [LibraryDatabase].
final libraryDatabaseProvider = Provider<LibraryDatabase>((ref) {
  final factoryOverride = ref.watch(libraryDatabaseFactoryOverrideProvider);
  final pathOverride = ref.watch(libraryDatabasePathOverrideProvider);
  final libraryDb = LibraryDatabase(
    databaseFactoryOverride: factoryOverride,
    databasePathOverride: pathOverride,
  );
  ref.onDispose(() {
    libraryDb.close();
  });
  return libraryDb;
});
