import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/native/native_pdf_platform.dart';
import '../../library/data/document_library_repository.dart';

typedef IncomingPdfOpenedCallback = void Function(PdfDocumentRecord record);

/// Coordinates OS `"Open PDF With..."` and `"Share PDF to..."` intents over
/// `'com.scanbinder.pdfconverter/open_with'`, importing incoming PDFs into
/// SQLite and routing directly to `PdfViewerScreen` with Quick Actions.
class IncomingPdfCoordinator {
  IncomingPdfCoordinator({
    required this.repository,
    MethodChannel? channel,
  }) : _channel = channel ?? const MethodChannel(NativePdfChannels.openWith) {
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  final DocumentLibraryRepository repository;
  final MethodChannel _channel;

  IncomingPdfOpenedCallback? onIncomingPdfImported;
  bool _initialConsumed = false;

  /// Polls `consumeInitialSharedPdf` once after initial frame to handle
  /// cold-start PDF launches.
  Future<PdfDocumentRecord?> consumeInitialIfNeeded() async {
    if (_initialConsumed) return null;
    _initialConsumed = true;

    try {
      final raw = await _channel
          .invokeMethod<Map<Object?, Object?>>('consumeInitialSharedPdf');
      if (raw == null) return null;
      return await _processIncomingMap(raw);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<Object?> _handleNativeCall(MethodCall call) async {
    if (call.method == 'onIncomingPdf') {
      final raw = call.arguments;
      if (raw is Map<Object?, Object?>) {
        await _processIncomingMap(raw);
      }
    }
    return null;
  }

  Future<PdfDocumentRecord?> _processIncomingMap(
    Map<Object?, Object?> map,
  ) async {
    final path = (map['path'] as String?)?.trim() ?? '';
    if (path.isEmpty) return null;
    final title = (map['title'] as String?)?.trim();

    try {
      final record = await repository.importExternalPdfFile(
        sourcePath: path,
        preferredTitle: (title != null && title.isNotEmpty) ? title : null,
        sourceTool: DocumentSourceTool.imported,
      );
      onIncomingPdfImported?.call(record);
      return record;
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    onIncomingPdfImported = null;
    _channel.setMethodCallHandler(null);
  }
}

/// Riverpod provider exposing [IncomingPdfCoordinator].
final incomingPdfCoordinatorProvider = Provider<IncomingPdfCoordinator>((ref) {
  final repository = ref.watch(documentLibraryRepositoryProvider);
  final coordinator = IncomingPdfCoordinator(repository: repository);
  ref.onDispose(coordinator.dispose);
  return coordinator;
});
