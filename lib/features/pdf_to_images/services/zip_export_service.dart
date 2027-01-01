import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/native/native_pdf_models.dart';

/// Packages exported high-DPI JPG/PNG pages into a clean `.zip` archive using
/// `package:archive/archive.dart` (`Archive`, `ArchiveFile`, `ZipEncoder`).
class ZipExportService {
  ZipExportService({
    this.outputDirectoryOverride,
  });

  final Directory? outputDirectoryOverride;
  Directory? _fallbackTempDir;

  Future<String> createImagesZip({
    required List<String> imagePaths,
    required String baseName,
  }) async {
    if (imagePaths.isEmpty) {
      throw const NativePdfException(
        code: NativePdfException.invalidArgs,
        message: 'createImagesZip requires at least one image path.',
      );
    }

    final sanitizedStem = _sanitizeBaseName(baseName);
    final archive = Archive();

    for (var i = 0; i < imagePaths.length; i++) {
      final path = imagePaths[i];
      final file = File(path);
      if (!file.existsSync()) {
        throw NativePdfException(
          code: NativePdfException.fileNotFound,
          message: 'Image file missing while creating ZIP: $path',
        );
      }
      final bytes = file.readAsBytesSync();
      final ext = p.extension(path).isNotEmpty ? p.extension(path) : '.jpg';
      final entryName =
          '${sanitizedStem}_p${(i + 1).toString().padLeft(3, '0')}$ext';
      archive.addFile(ArchiveFile(entryName, bytes.length, bytes));
    }

    final zipBytes = ZipEncoder().encode(archive);
    final outDir = await _resolveExportsDir();
    final outZipPath = p.join(outDir.path, '${sanitizedStem}_images.zip');
    File(outZipPath).writeAsBytesSync(zipBytes, flush: true);
    return outZipPath;
  }

  Future<Directory> _resolveExportsDir() async {
    if (outputDirectoryOverride != null) {
      if (!outputDirectoryOverride!.existsSync()) {
        outputDirectoryOverride!.createSync(recursive: true);
      }
      return outputDirectoryOverride!;
    }
    try {
      final temp = await getTemporaryDirectory();
      final dir = Directory(p.join(temp.path, 'exports'));
      if (!dir.existsSync()) {
        dir.createSync(recursive: true);
      }
      return dir;
    } on MissingPluginException {
      return _fallbackTempDir ??=
          Directory.systemTemp.createTempSync('scanbinder_zip_exports_');
    }
  }

  static String _sanitizeBaseName(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll(RegExp(r'[/\\:*?"<>|]'), '_')
        .replaceAll(RegExp(r'\s+'), '_');
    return cleaned.isEmpty ? 'exported_pages' : cleaned;
  }
}

final zipExportDirectoryOverrideProvider = Provider<Directory?>((ref) => null);

final zipExportServiceProvider = Provider<ZipExportService>((ref) {
  final dirOverride = ref.watch(zipExportDirectoryOverrideProvider);
  return ZipExportService(outputDirectoryOverride: dirOverride);
});
