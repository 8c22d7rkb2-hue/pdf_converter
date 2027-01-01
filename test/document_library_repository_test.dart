import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/core/native/mock_native_pdf_platform.dart';
import 'package:pdf_converter/core/native/native_pdf_models.dart';
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:pdf_converter/features/viewer/services/pdf_thumbnail_cache.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Directory tempDir;
  late MockNativePdfPlatform mockNative;
  late LibraryDatabase libraryDb;
  late PdfThumbnailCache thumbCache;
  late DocumentLibraryRepository repository;
  late DateTime simulatedNow;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('scanbinder_repo_test_');
    mockNative = MockNativePdfPlatform(
      workingDirectory: Directory(p.join(tempDir.path, 'native_work')),
    );
    libraryDb = LibraryDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: p.join(tempDir.path, 'test_library.db'),
    );
    thumbCache = PdfThumbnailCache(nativePdf: mockNative, maxEntries: 10);
    simulatedNow = DateTime(2026, 12, 31, 12, 0, 0);
    repository = DocumentLibraryRepository(
      libraryDatabase: libraryDb,
      nativePdf: mockNative,
      thumbnailCache: thumbCache,
      managedDirectoryOverride: Directory(p.join(tempDir.path, 'managed_lib')),
      clock: () {
        simulatedNow = simulatedNow.add(const Duration(seconds: 1));
        return simulatedNow;
      },
    );
  });

  tearDown(() async {
    await repository.dispose();
    await libraryDb.close();
    await mockNative.dispose();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('SQLite DocumentLibraryRepository & Vault Isolation', () {
    test('Imports standard and password-locked PDFs into real SQLite and copies into managed directory', () async {
      final standardSeed = await mockNative.seedSamplePdf(
        fileName: 'tax_receipt_2026.pdf',
        pageCount: 4,
        targetSizeBytes: 540000,
      );

      final importedStandard = await repository.importExternalPdfFile(
        sourcePath: standardSeed.path,
        preferredTitle: 'Tax Receipt 2026.pdf',
      );

      expect(libraryDb.isBackedBySqlite, isTrue);
      expect(importedStandard.title, 'Tax Receipt 2026');
      expect(importedStandard.pageCount, 4);
      expect(importedStandard.fileSizeBytes, 540000);
      expect(importedStandard.isEncrypted, isFalse);
      expect(importedStandard.filePath, isNot(equals(standardSeed.path)));
      expect(File(importedStandard.filePath).existsSync(), isTrue);

      // Lock a PDF so inspectPdf without password throws PASSWORD_REQUIRED.
      final lockedNative = await mockNative.lockPdfWithPassword(
        PasswordProtectRequest(
          inputPath: standardSeed.path,
          userPassword: 'vault-password',
          outputFileName: 'encrypted_contract.pdf',
        ),
      );
      // Register locked path in mock for its copied managed destination too by
      // re-locking directly or testing graceful PASSWORD_REQUIRED fallback:
      // Note: when copied to a new managed path, let's verify direct import of a
      // file already inside managed directory preserves locked metadata!
      final managedDir = await repository.resolveManagedLibraryDirectory();
      final managedLockedSeed = await MockNativePdfPlatform(
        workingDirectory: managedDir,
      ).seedSamplePdf(fileName: 'in_managed.pdf', pageCount: 2);
      final lockedInManaged = await mockNative.lockPdfWithPassword(
        PasswordProtectRequest(
          inputPath: managedLockedSeed.path,
          userPassword: 'secret',
          outputFileName: 'locked_managed.pdf',
        ),
      );
      // Move locked file into managedDir while keeping mock registry path via copy + lock:
      final directManagedTarget =
          p.join(managedDir.path, p.basename(lockedInManaged.path));
      File(lockedInManaged.path).copySync(directManagedTarget);
      final mockInManaged = MockNativePdfPlatform(workingDirectory: managedDir);
      final plainInManaged = await mockInManaged.seedSamplePdf(
        fileName: 'plain_in_managed.pdf',
        pageCount: 3,
      );
      final lockedDirect = await mockInManaged.lockPdfWithPassword(
        PasswordProtectRequest(
          inputPath: plainInManaged.path,
          userPassword: 'pw123',
          outputFileName: 'locked_direct.pdf',
        ),
      );

      final repoOnManagedMock = DocumentLibraryRepository(
        libraryDatabase: libraryDb,
        nativePdf: mockInManaged,
        managedDirectoryOverride: managedDir,
      );
      final importedLocked = await repoOnManagedMock.importExternalPdfFile(
        sourcePath: lockedDirect.path,
        preferredTitle: 'Confidential NDA',
      );
      expect(importedLocked.isEncrypted, isTrue);
      expect(importedLocked.pageCount, 0);
      expect(importedLocked.fileSizeBytes, greaterThan(0));
      expect(lockedNative.isEncrypted, isTrue);

      await repoOnManagedMock.updateMetadataAfterUnlock(
        importedLocked.id,
        pageCount: 3,
      );
      final refreshed =
          await repoOnManagedMock.getDocumentById(importedLocked.id);
      expect(refreshed?.pageCount, 3);

      await repoOnManagedMock.dispose();
      await mockInManaged.dispose();
    });

    test('Supports rename, favorite filter, search query, and all 3 sort orders', () async {
      final small = await mockNative.seedSamplePdf(
        fileName: 'alpha.pdf',
        pageCount: 1,
        targetSizeBytes: 120000,
      );
      final large = await mockNative.seedSamplePdf(
        fileName: 'charlie.pdf',
        pageCount: 9,
        targetSizeBytes: 2400000,
      );
      final medium = await mockNative.seedSamplePdf(
        fileName: 'bravo.pdf',
        pageCount: 3,
        targetSizeBytes: 640000,
      );

      final docA = await repository.importExternalPdfFile(
        sourcePath: small.path,
        preferredTitle: 'Charlie Report',
      );
      final docB = await repository.importExternalPdfFile(
        sourcePath: large.path,
        preferredTitle: 'Alpha Ledger',
      );
      final docC = await repository.importExternalPdfFile(
        sourcePath: medium.path,
        preferredTitle: 'Bravo Invoice',
      );

      // Rename docA -> Zeta Summary
      final renamed = await repository.renameDocument(docA.id, 'Zeta Summary');
      expect(renamed?.title, 'Zeta Summary');

      // Sort by Name A-Z
      final byTitle = await repository.listLibraryDocuments(
        sort: LibrarySortOrder.titleAsc,
      );
      expect(
        byTitle.map((d) => d.title).toList(),
        equals(<String>['Alpha Ledger', 'Bravo Invoice', 'Zeta Summary']),
      );

      // Sort by Largest Size
      final bySize = await repository.listLibraryDocuments(
        sort: LibrarySortOrder.sizeDesc,
      );
      expect(
        bySize.map((d) => d.id).toList(),
        equals(<String>[docB.id, docC.id, docA.id]),
      );

      // Search query filter
      final searched = await repository.listLibraryDocuments(
        searchQuery: 'bravo',
      );
      expect(searched.single.id, docC.id);

      // Favorites filter
      await repository.toggleFavorite(docB.id);
      final favs = await repository.listLibraryDocuments(favoritesOnly: true);
      expect(favs.single.id, docB.id);
    });

    test('Folder CRUD and ON DELETE SET NULL keeps documents intact when folder is deleted', () async {
      final seed = await mockNative.seedSamplePdf(fileName: 'receipt.pdf');
      final folder = await repository.createFolder('Receipts 2026');
      expect((await repository.listFolders()).single.name, 'Receipts 2026');

      final doc = await repository.importExternalPdfFile(
        sourcePath: seed.path,
        preferredTitle: 'Hotel Receipt',
        folderId: folder.id,
      );

      final inFolder = await repository.listLibraryDocuments(
        folderId: folder.id,
      );
      expect(inFolder.single.id, doc.id);

      final renamedFolder =
          await repository.renameFolder(folder.id, 'Travel Receipts');
      expect(renamedFolder?.name, 'Travel Receipts');

      // Delete folder -> SQLite foreign key ON DELETE SET NULL clears folder_id
      await repository.deleteFolder(folder.id);
      expect(await repository.listFolders(), isEmpty);

      final survivingDoc = await repository.getDocumentById(doc.id);
      expect(survivingDoc, isNotNull);
      expect(survivingDoc!.folderId, isNull);
      expect((await repository.listLibraryDocuments()).single.id, doc.id);
    });

    test('Strict is_vaulted isolation hides vaulted PDFs from Recent & Library and purges thumbnail cache', () async {
      final publicSeed = await mockNative.seedSamplePdf(fileName: 'public.pdf');
      final secretSeed = await mockNative.seedSamplePdf(fileName: 'secret.pdf');

      final publicDoc = await repository.importExternalPdfFile(
        sourcePath: publicSeed.path,
        preferredTitle: 'Public Brochure',
      );
      final secretDoc = await repository.importExternalPdfFile(
        sourcePath: secretSeed.path,
        preferredTitle: 'Passport Scan',
      );

      // Warm thumbnail cache for secretDoc
      await thumbCache.loadThumbnail(
        filePath: secretDoc.filePath,
        fileSizeBytes: secretDoc.fileSizeBytes,
        pageIndex: 0,
      );
      expect(thumbCache.cachedEntryCount, 1);

      // Move secretDoc into Private Vault
      await repository.setDocumentVaulted(secretDoc.id, isVaulted: true);

      // Thumbnail cache entry for vaulted file is immediately purged
      expect(thumbCache.cachedEntryCount, 0);

      final libraryDocs = await repository.listLibraryDocuments();
      final recentDocs = await repository.listRecentDocuments();
      final vaultedDocs = await repository.listVaultedDocuments();

      expect(libraryDocs.map((d) => d.id), equals(<String>[publicDoc.id]));
      expect(recentDocs.map((d) => d.id), equals(<String>[publicDoc.id]));
      expect(
        (await repository.getLastOpenedPublicDocument())?.id,
        publicDoc.id,
      );
      expect(vaultedDocs.map((d) => d.id), equals(<String>[secretDoc.id]));
      expect(await repository.countVaultedDocuments(), 1);
    });
  });
}
