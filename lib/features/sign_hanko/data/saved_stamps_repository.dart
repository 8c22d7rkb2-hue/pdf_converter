import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/signature_stroke_model.dart';

/// Offline repository persisting reusable Signatures and Hanko (`電子印鑑`) seals
/// under `<appDocumentsDir>/stamps/` (`stamps_manifest.json` + `<id>.png`).
class SavedStampsRepository {
  SavedStampsRepository({
    this.directoryOverride,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String manifestFileName = 'stamps_manifest.json';

  final Directory? directoryOverride;
  final DateTime Function() _clock;

  Directory? _fallbackTempDir;
  int _seq = 0;

  Future<Directory> _resolveStampsDirectory() async {
    if (directoryOverride != null) {
      if (!directoryOverride!.existsSync()) {
        directoryOverride!.createSync(recursive: true);
      }
      return directoryOverride!;
    }
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docs.path, 'stamps'));
      if (!dir.existsSync()) {
        dir.createSync(recursive: true);
      }
      return dir;
    } on MissingPluginException {
      return _fallbackTempDir ??=
          Directory.systemTemp.createTempSync('scanbinder_saved_stamps_');
    }
  }

  Future<List<SavedStampAsset>> listStamps() async {
    final dir = await _resolveStampsDirectory();
    final manifestFile = File(p.join(dir.path, manifestFileName));
    if (!manifestFile.existsSync()) {
      return const <SavedStampAsset>[];
    }

    try {
      final raw = manifestFile.readAsStringSync();
      final decoded = jsonDecode(raw);
      if (decoded is! List<Object?>) return const <SavedStampAsset>[];

      final assets = <SavedStampAsset>[];
      for (final item in decoded) {
        if (item is Map<Object?, Object?>) {
          final parsed = SavedStampAsset.fromJson(
            Map<String, Object?>.from(item),
          );
          if (parsed.pngPath.isNotEmpty && File(parsed.pngPath).existsSync()) {
            assets.add(parsed);
          }
        }
      }
      assets.sort((a, b) => b.createdAtMs.compareTo(a.createdAtMs));
      return assets;
    } catch (_) {
      return const <SavedStampAsset>[];
    }
  }

  Future<SavedStampAsset> saveStamp({
    required SavedStampKind kind,
    required String label,
    required Uint8List pngBytes,
    required double aspectRatio,
  }) async {
    final dir = await _resolveStampsDirectory();
    _seq += 1;
    final now = _clock();
    final id = 'stamp_${now.microsecondsSinceEpoch}_$_seq';
    final pngPath = p.join(dir.path, '$id.png');
    File(pngPath).writeAsBytesSync(pngBytes, flush: true);

    final created = SavedStampAsset(
      id: id,
      kind: kind,
      label: label.trim().isEmpty ? 'Stamp' : label.trim(),
      pngPath: pngPath,
      aspectRatio: aspectRatio.clamp(0.15, 8.0),
      createdAtMs: now.millisecondsSinceEpoch,
    );

    final existing = await listStamps();
    final updated = <SavedStampAsset>[created, ...existing];
    _writeManifestSync(dir, updated);
    return created;
  }

  Future<void> deleteStamp(String id) async {
    final dir = await _resolveStampsDirectory();
    final existing = await listStamps();
    final remaining = <SavedStampAsset>[];

    for (final item in existing) {
      if (item.id == id) {
        final file = File(item.pngPath);
        if (file.existsSync()) {
          try {
            file.deleteSync();
          } on FileSystemException {
            // Best-effort local cleanup.
          }
        }
      } else {
        remaining.add(item);
      }
    }
    _writeManifestSync(dir, remaining);
  }

  void _writeManifestSync(Directory dir, List<SavedStampAsset> items) {
    final manifestFile = File(p.join(dir.path, manifestFileName));
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    manifestFile.writeAsStringSync(encoded, flush: true);
  }
}

final savedStampsDirectoryOverrideProvider =
    Provider<Directory?>((ref) => null);

final savedStampsRepositoryProvider = Provider<SavedStampsRepository>((ref) {
  final dirOverride = ref.watch(savedStampsDirectoryOverrideProvider);
  return SavedStampsRepository(directoryOverride: dirOverride);
});
