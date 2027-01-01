import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/native/native_pdf_models.dart';
import '../../../core/native/native_pdf_platform.dart';
import '../../viewer/services/pdf_thumbnail_cache.dart';
import 'library_database.dart';

/// Origin tool tag stored in `documents.source_tool`.
enum DocumentSourceTool {
  imported('imported'),
  cameraScan('camera_scan'),
  photoToPdf('photo_to_pdf'),
  compressed('compressed'),
  merged('merged'),
  organized('organized'),
  signedHanko('signed_hanko'),
  passwordLocked('password_locked'),
  passwordUnlocked('password_unlocked');

  const DocumentSourceTool(this.wireKey);
  final String wireKey;

  static DocumentSourceTool fromWireKey(String key) {
    for (final value in DocumentSourceTool.values) {
      if (value.wireKey == key || value.name == key) {
        return value;
      }
    }
    return DocumentSourceTool.imported;
  }
}

/// Library sort orders supported in the Library tab.
enum LibrarySortOrder {
  recent,
  titleAsc,
  sizeDesc,
}

/// Immutable user-created folder record from `folders` table.
@immutable
class DocumentFolder {
  const DocumentFolder({
    required this.id,
    required this.name,
    required this.accentHex,
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  final String id;
  final String name;
  final String accentHex;
  final int createdAtMs;
  final int updatedAtMs;

  Map<String, Object?> toSqlMap() => <String, Object?>{
        'id': id,
        'name': name,
        'accent_hex': accentHex,
        'created_at_ms': createdAtMs,
        'updated_at_ms': updatedAtMs,
      };

  factory DocumentFolder.fromSqlMap(Map<String, Object?> row) {
    return DocumentFolder(
      id: row['id'] as String? ?? '',
      name: row['name'] as String? ?? '',
      accentHex: row['accent_hex'] as String? ?? '#DC2626',
      createdAtMs: (row['created_at_ms'] as num?)?.toInt() ?? 0,
      updatedAtMs: (row['updated_at_ms'] as num?)?.toInt() ?? 0,
    );
  }

  DocumentFolder copyWith({
    String? name,
    String? accentHex,
    int? updatedAtMs,
  }) {
    return DocumentFolder(
      id: id,
      name: name ?? this.name,
      accentHex: accentHex ?? this.accentHex,
      createdAtMs: createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    );
  }
}

/// Immutable PDF document metadata record from `documents` table.
@immutable
class PdfDocumentRecord {
  const PdfDocumentRecord({
    required this.id,
    required this.title,
    required this.filePath,
    required this.fileSizeBytes,
    required this.pageCount,
    required this.sourceTool,
    required this.isFavorite,
    required this.isVaulted,
    required this.isEncrypted,
    required this.createdAtMs,
    required this.lastOpenedAtMs,
    this.folderId,
  });

  final String id;
  final String title;
  final String filePath;
  final int fileSizeBytes;
  final int pageCount;
  final DocumentSourceTool sourceTool;
  final String? folderId;
  final bool isFavorite;
  final bool isVaulted;
  final bool isEncrypted;
  final int createdAtMs;
  final int lastOpenedAtMs;

  DateTime get createdAt => DateTime.fromMillisecondsSinceEpoch(createdAtMs);
  DateTime get lastOpenedAt =>
      DateTime.fromMillisecondsSinceEpoch(lastOpenedAtMs);

  Map<String, Object?> toSqlMap() => <String, Object?>{
        'id': id,
        'title': title,
        'file_path': filePath,
        'file_size_bytes': fileSizeBytes,
        'page_count': pageCount,
        'source_tool': sourceTool.wireKey,
        'folder_id': folderId,
        'is_favorite': isFavorite ? 1 : 0,
        'is_vaulted': isVaulted ? 1 : 0,
        'is_encrypted': isEncrypted ? 1 : 0,
        'created_at_ms': createdAtMs,
        'last_opened_at_ms': lastOpenedAtMs,
      };

  factory PdfDocumentRecord.fromSqlMap(Map<String, Object?> row) {
    return PdfDocumentRecord(
      id: row['id'] as String? ?? '',
      title: row['title'] as String? ?? 'Document',
      filePath: row['file_path'] as String? ?? '',
      fileSizeBytes: (row['file_size_bytes'] as num?)?.toInt() ?? 0,
      pageCount: (row['page_count'] as num?)?.toInt() ?? 0,
      sourceTool: DocumentSourceTool.fromWireKey(
        row['source_tool'] as String? ?? 'imported',
      ),
      folderId: row['folder_id'] as String?,
      isFavorite: ((row['is_favorite'] as num?)?.toInt() ?? 0) != 0,
      isVaulted: ((row['is_vaulted'] as num?)?.toInt() ?? 0) != 0,
      isEncrypted: ((row['is_encrypted'] as num?)?.toInt() ?? 0) != 0,
      createdAtMs: (row['created_at_ms'] as num?)?.toInt() ?? 0,
      lastOpenedAtMs: (row['last_opened_at_ms'] as num?)?.toInt() ?? 0,
    );
  }

  PdfDocumentRecord copyWith({
    String? title,
    String? filePath,
    int? fileSizeBytes,
    int? pageCount,
    DocumentSourceTool? sourceTool,
    String? folderId,
    bool clearFolderId = false,
    bool? isFavorite,
    bool? isVaulted,
    bool? isEncrypted,
    int? lastOpenedAtMs,
  }) {
    return PdfDocumentRecord(
      id: id,
      title: title ?? this.title,
      filePath: filePath ?? this.filePath,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      pageCount: pageCount ?? this.pageCount,
      sourceTool: sourceTool ?? this.sourceTool,
      folderId: clearFolderId ? null : (folderId ?? this.folderId),
      isFavorite: isFavorite ?? this.isFavorite,
      isVaulted: isVaulted ?? this.isVaulted,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      createdAtMs: createdAtMs,
      lastOpenedAtMs: lastOpenedAtMs ?? this.lastOpenedAtMs,
    );
  }
}

/// Optional managed library directory override for isolated unit/widget tests.
final libraryManagedDirectoryOverrideProvider =
    Provider<Directory?>((ref) => null);

/// Repository managing SQLite `documents` & `folders` with strict `is_vaulted`
/// isolation and managed app-storage file hygiene.
class DocumentLibraryRepository {
  DocumentLibraryRepository({
    required this.libraryDatabase,
    required this.nativePdf,
    this.thumbnailCache,
    this.managedDirectoryOverride,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final LibraryDatabase libraryDatabase;
  final NativePdfPlatform nativePdf;
  final PdfThumbnailCache? thumbnailCache;
  final Directory? managedDirectoryOverride;
  final DateTime Function() _clock;

  Directory? _cachedFallbackDir;
  int _idCounter = 0;

  // Fallback in-memory tables ONLY used when desktop widget tests run without
  // injecting `databaseFactoryFfi`.
  final Map<String, DocumentFolder> _memFolders = <String, DocumentFolder>{};
  final Map<String, PdfDocumentRecord> _memDocs =
      <String, PdfDocumentRecord>{};

  final StreamController<int> _changeController =
      StreamController<int>.broadcast();
  int _revision = 0;

  Stream<int> get changes => _changeController.stream;
  int get currentRevision => _revision;

  void _notifyChanged() {
    _revision += 1;
    if (!_changeController.isClosed) {
      _changeController.add(_revision);
    }
  }

  String _generateId(String prefix) {
    _idCounter += 1;
    final micros = _clock().microsecondsSinceEpoch;
    return '${prefix}_${micros}_$_idCounter';
  }

  Future<Directory> resolveManagedLibraryDirectory() async {
    final overrideDir = managedDirectoryOverride;
    if (overrideDir != null) {
      if (!overrideDir.existsSync()) {
        overrideDir.createSync(recursive: true);
      }
      return overrideDir;
    }

    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final libDir = Directory(p.join(docsDir.path, 'library'));
      if (!libDir.existsSync()) {
        libDir.createSync(recursive: true);
      }
      return libDir;
    } on MissingPluginException {
      return _cachedFallbackDir ??=
          Directory.systemTemp.createTempSync('scanbinder_managed_lib_');
    }
  }

  /// Copies an external/temporary PDF into managed app storage (unless already
  /// stored there), inspects metadata via [NativePdfPlatform.inspectPdf]
  /// (gracefully handling `PASSWORD_REQUIRED` encrypted PDFs), and persists
  /// the record into SQLite.
  Future<PdfDocumentRecord> importExternalPdfFile({
    required String sourcePath,
    String? preferredTitle,
    DocumentSourceTool sourceTool = DocumentSourceTool.imported,
    String? folderId,
  }) async {
    final srcFile = File(sourcePath);
    if (!srcFile.existsSync()) {
      throw NativePdfException(
        code: NativePdfException.fileNotFound,
        message: 'Cannot import missing PDF at path: $sourcePath',
      );
    }

    final docId = _generateId('doc');
    final managedDir = await resolveManagedLibraryDirectory();
    final normManagedRoot = p.normalize(managedDir.path).toLowerCase();
    final normSource = p.normalize(srcFile.path).toLowerCase();

    final String managedPath;
    if (normSource.startsWith(normManagedRoot)) {
      managedPath = srcFile.path;
    } else {
      managedPath = p.join(managedDir.path, '$docId.pdf');
      srcFile.copySync(managedPath);
    }

    int pageCount = 0;
    int fileSizeBytes = File(managedPath).lengthSync();
    bool isEncrypted = false;

    try {
      final info = await nativePdf.inspectPdf(managedPath);
      pageCount = info.pageCount;
      fileSizeBytes =
          info.fileSizeBytes > 0 ? info.fileSizeBytes : fileSizeBytes;
      isEncrypted = info.isEncrypted;
    } on NativePdfException catch (error) {
      if (error.code == NativePdfException.passwordRequired) {
        isEncrypted = true;
        pageCount = 0;
      } else {
        rethrow;
      }
    }

    final resolvedTitle = _cleanDisplayTitle(
      preferredTitle ?? p.basenameWithoutExtension(sourcePath),
    );
    final nowMs = _clock().millisecondsSinceEpoch;

    final record = PdfDocumentRecord(
      id: docId,
      title: resolvedTitle,
      filePath: managedPath,
      fileSizeBytes: fileSizeBytes,
      pageCount: pageCount,
      sourceTool: sourceTool,
      folderId: folderId,
      isFavorite: false,
      isVaulted: false,
      isEncrypted: isEncrypted,
      createdAtMs: nowMs,
      lastOpenedAtMs: nowMs,
    );

    await _insertDocumentRecord(record);
    _notifyChanged();
    return record;
  }

  /// Registers a PDF produced by one of the offline studio tools (Scan, Photo
  /// to PDF, Compressor, Merger, Organizer, Hanko Signer, or AES Lock/Unlock).
  Future<PdfDocumentRecord> registerGeneratedPdf({
    required String filePath,
    required String title,
    required DocumentSourceTool sourceTool,
    int? pageCount,
    int? fileSizeBytes,
    bool isEncrypted = false,
    String? folderId,
  }) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw NativePdfException(
        code: NativePdfException.fileNotFound,
        message: 'Generated PDF not found at path: $filePath',
      );
    }

    int resolvedPages = pageCount ?? 0;
    int resolvedSize = fileSizeBytes ?? file.lengthSync();
    bool resolvedEncrypted = isEncrypted;

    if (pageCount == null && !isEncrypted) {
      try {
        final inspected = await nativePdf.inspectPdf(filePath);
        resolvedPages = inspected.pageCount;
        resolvedSize = inspected.fileSizeBytes;
        resolvedEncrypted = inspected.isEncrypted;
      } on NativePdfException catch (error) {
        if (error.code == NativePdfException.passwordRequired) {
          resolvedEncrypted = true;
        } else {
          rethrow;
        }
      }
    }

    final nowMs = _clock().millisecondsSinceEpoch;
    final record = PdfDocumentRecord(
      id: _generateId('doc'),
      title: _cleanDisplayTitle(title),
      filePath: filePath,
      fileSizeBytes: resolvedSize,
      pageCount: resolvedPages,
      sourceTool: sourceTool,
      folderId: folderId,
      isFavorite: false,
      isVaulted: false,
      isEncrypted: resolvedEncrypted,
      createdAtMs: nowMs,
      lastOpenedAtMs: nowMs,
    );

    await _insertDocumentRecord(record);
    _notifyChanged();
    return record;
  }

  Future<void> _insertDocumentRecord(PdfDocumentRecord record) async {
    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      await db.insert(
        'documents',
        record.toSqlMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } else {
      _memDocs[record.id] = record;
    }
  }

  Future<PdfDocumentRecord?> getDocumentById(String id) async {
    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      final rows = await db.query(
        'documents',
        where: 'id = ?',
        whereArgs: <Object>[id],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return PdfDocumentRecord.fromSqlMap(rows.first);
    }
    return _memDocs[id];
  }

  /// Lists public (non-vaulted: `WHERE is_vaulted = 0`) library documents.
  Future<List<PdfDocumentRecord>> listLibraryDocuments({
    String? searchQuery,
    String? folderId,
    bool favoritesOnly = false,
    LibrarySortOrder sort = LibrarySortOrder.recent,
  }) async {
    final db = await libraryDatabase.databaseOrNull();
    final trimmedSearch = searchQuery?.trim() ?? '';

    if (db != null) {
      final clauses = <String>['is_vaulted = 0'];
      final args = <Object>[];

      if (favoritesOnly) {
        clauses.add('is_favorite = 1');
      }
      if (folderId != null && folderId.isNotEmpty) {
        clauses.add('folder_id = ?');
        args.add(folderId);
      }
      if (trimmedSearch.isNotEmpty) {
        clauses.add('LOWER(title) LIKE ?');
        args.add('%${trimmedSearch.toLowerCase()}%');
      }

      final orderBy = switch (sort) {
        LibrarySortOrder.recent => 'last_opened_at_ms DESC, created_at_ms DESC',
        LibrarySortOrder.titleAsc => 'LOWER(title) ASC, last_opened_at_ms DESC',
        LibrarySortOrder.sizeDesc =>
          'file_size_bytes DESC, last_opened_at_ms DESC',
      };

      final rows = await db.query(
        'documents',
        where: clauses.join(' AND '),
        whereArgs: args,
        orderBy: orderBy,
      );
      return rows.map(PdfDocumentRecord.fromSqlMap).toList(growable: false);
    }

    final filtered = _memDocs.values.where((doc) {
      if (doc.isVaulted) return false;
      if (favoritesOnly && !doc.isFavorite) return false;
      if (folderId != null && folderId.isNotEmpty && doc.folderId != folderId) {
        return false;
      }
      if (trimmedSearch.isNotEmpty &&
          !doc.title.toLowerCase().contains(trimmedSearch.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    switch (sort) {
      case LibrarySortOrder.recent:
        filtered.sort(
          (a, b) => b.lastOpenedAtMs.compareTo(a.lastOpenedAtMs),
        );
      case LibrarySortOrder.titleAsc:
        filtered.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      case LibrarySortOrder.sizeDesc:
        filtered.sort((a, b) => b.fileSizeBytes.compareTo(a.fileSizeBytes));
    }
    return filtered;
  }

  /// Lists most recently opened non-vaulted (`WHERE is_vaulted = 0`) PDFs.
  Future<List<PdfDocumentRecord>> listRecentDocuments({int limit = 5}) async {
    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      final rows = await db.query(
        'documents',
        where: 'is_vaulted = 0',
        orderBy: 'last_opened_at_ms DESC, created_at_ms DESC',
        limit: limit,
      );
      return rows.map(PdfDocumentRecord.fromSqlMap).toList(growable: false);
    }

    final items = _memDocs.values.where((d) => !d.isVaulted).toList()
      ..sort((a, b) => b.lastOpenedAtMs.compareTo(a.lastOpenedAtMs));
    return items.take(limit).toList(growable: false);
  }

  /// Lists strictly vaulted documents (`WHERE is_vaulted = 1`).
  Future<List<PdfDocumentRecord>> listVaultedDocuments({
    String? searchQuery,
  }) async {
    final db = await libraryDatabase.databaseOrNull();
    final trimmed = searchQuery?.trim() ?? '';

    if (db != null) {
      final clauses = <String>['is_vaulted = 1'];
      final args = <Object>[];
      if (trimmed.isNotEmpty) {
        clauses.add('LOWER(title) LIKE ?');
        args.add('%${trimmed.toLowerCase()}%');
      }
      final rows = await db.query(
        'documents',
        where: clauses.join(' AND '),
        whereArgs: args,
        orderBy: 'last_opened_at_ms DESC',
      );
      return rows.map(PdfDocumentRecord.fromSqlMap).toList(growable: false);
    }

    return _memDocs.values.where((doc) {
      if (!doc.isVaulted) return false;
      if (trimmed.isNotEmpty &&
          !doc.title.toLowerCase().contains(trimmed.toLowerCase())) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.lastOpenedAtMs.compareTo(a.lastOpenedAtMs));
  }

  /// Counts vaulted documents without exposing filenames or paths to locked UI.
  Future<int> countVaultedDocuments() async {
    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      final result = await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM documents WHERE is_vaulted = 1;',
      );
      if (result.isEmpty) return 0;
      return (result.first['cnt'] as num?)?.toInt() ?? 0;
    }
    return _memDocs.values.where((d) => d.isVaulted).length;
  }

  Future<PdfDocumentRecord?> getLastOpenedPublicDocument() async {
    final recent = await listRecentDocuments(limit: 1);
    return recent.isEmpty ? null : recent.first;
  }

  Future<void> markDocumentOpened(String id) async {
    final nowMs = _clock().millisecondsSinceEpoch;
    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      await db.update(
        'documents',
        <String, Object?>{'last_opened_at_ms': nowMs},
        where: 'id = ?',
        whereArgs: <Object>[id],
      );
    } else {
      final existing = _memDocs[id];
      if (existing != null) {
        _memDocs[id] = existing.copyWith(lastOpenedAtMs: nowMs);
      }
    }
    _notifyChanged();
  }

  Future<void> updateMetadataAfterUnlock(
    String id, {
    required int pageCount,
  }) async {
    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      await db.update(
        'documents',
        <String, Object?>{'page_count': pageCount},
        where: 'id = ?',
        whereArgs: <Object>[id],
      );
    } else {
      final existing = _memDocs[id];
      if (existing != null) {
        _memDocs[id] = existing.copyWith(pageCount: pageCount);
      }
    }
    _notifyChanged();
  }

  Future<PdfDocumentRecord?> renameDocument(String id, String newTitle) async {
    final clean = _cleanDisplayTitle(newTitle);
    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      await db.update(
        'documents',
        <String, Object?>{'title': clean},
        where: 'id = ?',
        whereArgs: <Object>[id],
      );
    } else {
      final existing = _memDocs[id];
      if (existing != null) {
        _memDocs[id] = existing.copyWith(title: clean);
      }
    }
    _notifyChanged();
    return getDocumentById(id);
  }

  Future<PdfDocumentRecord?> toggleFavorite(String id) async {
    final current = await getDocumentById(id);
    if (current == null) return null;
    final nextFav = !current.isFavorite;

    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      await db.update(
        'documents',
        <String, Object?>{'is_favorite': nextFav ? 1 : 0},
        where: 'id = ?',
        whereArgs: <Object>[id],
      );
    } else {
      _memDocs[id] = current.copyWith(isFavorite: nextFav);
    }
    _notifyChanged();
    return getDocumentById(id);
  }

  Future<PdfDocumentRecord?> setDocumentVaulted(
    String id, {
    required bool isVaulted,
  }) async {
    final current = await getDocumentById(id);
    if (current == null) return null;

    if (isVaulted) {
      thumbnailCache?.invalidateForPath(current.filePath);
    }

    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      await db.update(
        'documents',
        <String, Object?>{'is_vaulted': isVaulted ? 1 : 0},
        where: 'id = ?',
        whereArgs: <Object>[id],
      );
    } else {
      _memDocs[id] = current.copyWith(isVaulted: isVaulted);
    }
    _notifyChanged();
    return getDocumentById(id);
  }

  Future<PdfDocumentRecord?> moveDocumentToFolder(
    String id,
    String? folderId,
  ) async {
    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      await db.update(
        'documents',
        <String, Object?>{'folder_id': folderId},
        where: 'id = ?',
        whereArgs: <Object>[id],
      );
    } else {
      final existing = _memDocs[id];
      if (existing != null) {
        _memDocs[id] = existing.copyWith(
          folderId: folderId,
          clearFolderId: folderId == null,
        );
      }
    }
    _notifyChanged();
    return getDocumentById(id);
  }

  Future<void> deleteDocument(
    String id, {
    bool deleteManagedFile = true,
  }) async {
    final existing = await getDocumentById(id);
    if (existing != null) {
      thumbnailCache?.invalidateForPath(existing.filePath);
    }

    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      await db.delete(
        'documents',
        where: 'id = ?',
        whereArgs: <Object>[id],
      );
    } else {
      _memDocs.remove(id);
    }

    if (deleteManagedFile && existing != null) {
      final file = File(existing.filePath);
      if (file.existsSync()) {
        try {
          file.deleteSync();
        } on FileSystemException {
          // Best-effort cleanup of managed copy.
        }
      }
    }
    _notifyChanged();
  }

  // MARK: - Folder Operations

  Future<List<DocumentFolder>> listFolders() async {
    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      final rows = await db.query(
        'folders',
        orderBy: 'LOWER(name) ASC, created_at_ms ASC',
      );
      return rows.map(DocumentFolder.fromSqlMap).toList(growable: false);
    }
    final list = _memFolders.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  Future<DocumentFolder> createFolder(
    String name, {
    String accentHex = '#DC2626',
  }) async {
    final trimmed = name.trim();
    final safeName = trimmed.isEmpty ? 'Folder' : trimmed;
    final nowMs = _clock().millisecondsSinceEpoch;
    final folder = DocumentFolder(
      id: _generateId('fld'),
      name: safeName,
      accentHex: accentHex,
      createdAtMs: nowMs,
      updatedAtMs: nowMs,
    );

    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      await db.insert(
        'folders',
        folder.toSqlMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } else {
      _memFolders[folder.id] = folder;
    }
    _notifyChanged();
    return folder;
  }

  Future<DocumentFolder?> renameFolder(String id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return null;
    final nowMs = _clock().millisecondsSinceEpoch;

    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      await db.update(
        'folders',
        <String, Object?>{'name': trimmed, 'updated_at_ms': nowMs},
        where: 'id = ?',
        whereArgs: <Object>[id],
      );
      _notifyChanged();
      final rows = await db.query(
        'folders',
        where: 'id = ?',
        whereArgs: <Object>[id],
        limit: 1,
      );
      return rows.isEmpty ? null : DocumentFolder.fromSqlMap(rows.first);
    }

    final existing = _memFolders[id];
    if (existing == null) return null;
    final updated = existing.copyWith(name: trimmed, updatedAtMs: nowMs);
    _memFolders[id] = updated;
    _notifyChanged();
    return updated;
  }

  Future<void> deleteFolder(String id) async {
    final db = await libraryDatabase.databaseOrNull();
    if (db != null) {
      await db.delete(
        'folders',
        where: 'id = ?',
        whereArgs: <Object>[id],
      );
    } else {
      _memFolders.remove(id);
      for (final entry in _memDocs.entries.toList()) {
        if (entry.value.folderId == id) {
          _memDocs[entry.key] = entry.value.copyWith(clearFolderId: true);
        }
      }
    }
    _notifyChanged();
  }

  Future<void> dispose() async {
    await _changeController.close();
  }

  static String _cleanDisplayTitle(String raw) {
    var trimmed = raw.trim();
    if (trimmed.toLowerCase().endsWith('.pdf')) {
      trimmed = trimmed.substring(0, trimmed.length - 4).trim();
    }
    return trimmed.isEmpty ? 'Document' : trimmed;
  }
}

/// Riverpod provider supplying [DocumentLibraryRepository].
final documentLibraryRepositoryProvider =
    Provider<DocumentLibraryRepository>((ref) {
  final libraryDb = ref.watch(libraryDatabaseProvider);
  final nativePdf = ref.watch(nativePdfPlatformProvider);
  final thumbCache = ref.watch(pdfThumbnailCacheProvider);
  final managedDir = ref.watch(libraryManagedDirectoryOverrideProvider);

  final repo = DocumentLibraryRepository(
    libraryDatabase: libraryDb,
    nativePdf: nativePdf,
    thumbnailCache: thumbCache,
    managedDirectoryOverride: managedDir,
  );
  ref.onDispose(repo.dispose);
  return repo;
});

/// Reactive revision stream provider triggering automatic rebuilds of library queries.
final libraryRevisionStreamProvider = StreamProvider<int>((ref) async* {
  final repo = ref.watch(documentLibraryRepositoryProvider);
  yield repo.currentRevision;
  yield* repo.changes;
});

/// Reactive recent non-vaulted documents list for Bento Home Hub (top 5).
final recentDocumentsProvider =
    FutureProvider<List<PdfDocumentRecord>>((ref) async {
  ref.watch(libraryRevisionStreamProvider);
  final repo = ref.watch(documentLibraryRepositoryProvider);
  return repo.listRecentDocuments(limit: 5);
});

/// Reactive folder list for Library tab chips and Move-to-Folder sheets.
final libraryFoldersProvider = FutureProvider<List<DocumentFolder>>((ref) async {
  ref.watch(libraryRevisionStreamProvider);
  final repo = ref.watch(documentLibraryRepositoryProvider);
  return repo.listFolders();
});

/// Reactive vaulted document counter (exposes count ONLY while vault is locked).
final vaultedDocumentCountProvider = FutureProvider<int>((ref) async {
  ref.watch(libraryRevisionStreamProvider);
  final repo = ref.watch(documentLibraryRepositoryProvider);
  return repo.countVaultedDocuments();
});
