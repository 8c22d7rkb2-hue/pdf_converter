import 'dart:collection';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/native/native_pdf_platform.dart';

/// Bounded in-memory LRU cache (`maxEntries: 60`) for native-rendered PDF
/// page thumbnails with concurrent request deduplication.
class PdfThumbnailCache {
  PdfThumbnailCache({
    required this.nativePdf,
    this.maxEntries = 60,
  }) : assert(maxEntries > 0);

  final NativePdfPlatform nativePdf;
  final int maxEntries;

  final LinkedHashMap<String, Uint8List> _lru =
      LinkedHashMap<String, Uint8List>();
  final Map<String, Future<Uint8List>> _inFlight =
      <String, Future<Uint8List>>{};

  int get cachedEntryCount => _lru.length;

  static String buildCacheKey({
    required String filePath,
    required int fileSizeBytes,
    required int pageIndex,
    required int widthPx,
  }) {
    return '$filePath|$fileSizeBytes|$pageIndex|$widthPx';
  }

  /// Returns a cached PNG thumbnail immediately when available, or renders via
  /// [NativePdfPlatform.renderPageThumbnail] deduplicating concurrent requests.
  Uint8List? peek({
    required String filePath,
    required int fileSizeBytes,
    required int pageIndex,
    int widthPx = 360,
  }) {
    final key = buildCacheKey(
      filePath: filePath,
      fileSizeBytes: fileSizeBytes,
      pageIndex: pageIndex,
      widthPx: widthPx,
    );
    final hit = _lru.remove(key);
    if (hit != null) {
      _lru[key] = hit;
    }
    return hit;
  }

  Future<Uint8List> loadThumbnail({
    required String filePath,
    required int fileSizeBytes,
    required int pageIndex,
    int widthPx = 360,
    String? password,
  }) {
    final key = buildCacheKey(
      filePath: filePath,
      fileSizeBytes: fileSizeBytes,
      pageIndex: pageIndex,
      widthPx: widthPx,
    );

    final cached = _lru.remove(key);
    if (cached != null) {
      _lru[key] = cached;
      return Future<Uint8List>.value(cached);
    }

    final pending = _inFlight[key];
    if (pending != null) {
      return pending;
    }

    final future = nativePdf
        .renderPageThumbnail(
      path: filePath,
      pageIndex: pageIndex,
      widthPx: widthPx,
      password: password,
    )
        .then((bytes) {
      _inFlight.remove(key);
      _put(key, bytes);
      return bytes;
    }).catchError((Object error, StackTrace stackTrace) {
      _inFlight.remove(key);
      Error.throwWithStackTrace(error, stackTrace);
    });

    _inFlight[key] = future;
    return future;
  }

  void _put(String key, Uint8List bytes) {
    _lru.remove(key);
    _lru[key] = bytes;
    while (_lru.length > maxEntries) {
      _lru.remove(_lru.keys.first);
    }
  }

  /// Purges all cached page thumbnails associated with [filePath].
  void invalidateForPath(String filePath) {
    final prefix = '$filePath|';
    _lru.removeWhere((key, _) => key.startsWith(prefix));
    _inFlight.removeWhere((key, _) => key.startsWith(prefix));
  }

  void clearAll() {
    _lru.clear();
    _inFlight.clear();
  }
}

/// Riverpod provider supplying the shared [PdfThumbnailCache].
final pdfThumbnailCacheProvider = Provider<PdfThumbnailCache>((ref) {
  final nativePdf = ref.watch(nativePdfPlatformProvider);
  final cache = PdfThumbnailCache(nativePdf: nativePdf);
  ref.onDispose(cache.clearAll);
  return cache;
});
