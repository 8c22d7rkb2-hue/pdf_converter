import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../viewer/services/pdf_thumbnail_cache.dart';

/// Crisp static-skeleton native PDF thumbnail tile backed by [PdfThumbnailCache].
///
/// Avoids unbounded infinite spinner animations so widget tests settle cleanly.
class PdfPageThumbnailTile extends ConsumerStatefulWidget {
  const PdfPageThumbnailTile({
    super.key,
    required this.filePath,
    required this.fileSizeBytes,
    this.pageIndex = 0,
    this.widthPx = 360,
    this.isEncrypted = false,
    this.password,
    this.borderRadius = 8.0,
    this.fit = BoxFit.contain,
  });

  final String filePath;
  final int fileSizeBytes;
  final int pageIndex;
  final int widthPx;
  final bool isEncrypted;
  final String? password;
  final double borderRadius;
  final BoxFit fit;

  @override
  ConsumerState<PdfPageThumbnailTile> createState() =>
      _PdfPageThumbnailTileState();
}

class _PdfPageThumbnailTileState extends ConsumerState<PdfPageThumbnailTile> {
  Uint8List? _bytes;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant PdfPageThumbnailTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath ||
        oldWidget.fileSizeBytes != widget.fileSizeBytes ||
        oldWidget.pageIndex != widget.pageIndex ||
        oldWidget.widthPx != widget.widthPx ||
        oldWidget.isEncrypted != widget.isEncrypted ||
        oldWidget.password != widget.password) {
      _load();
    }
  }

  void _load() {
    if (widget.isEncrypted &&
        (widget.password == null || widget.password!.isEmpty)) {
      setState(() {
        _bytes = null;
        _hasError = false;
      });
      return;
    }

    final cache = ref.read(pdfThumbnailCacheProvider);
    final hit = cache.peek(
      filePath: widget.filePath,
      fileSizeBytes: widget.fileSizeBytes,
      pageIndex: widget.pageIndex,
      widthPx: widget.widthPx,
    );
    if (hit != null) {
      setState(() {
        _bytes = hit;
        _hasError = false;
      });
      return;
    }

    setState(() {
      _bytes = null;
      _hasError = false;
    });

    cache
        .loadThumbnail(
      filePath: widget.filePath,
      fileSizeBytes: widget.fileSizeBytes,
      pageIndex: widget.pageIndex,
      widthPx: widget.widthPx,
      password: widget.password,
    )
        .then((loaded) {
      if (!mounted) return;
      setState(() {
        _bytes = loaded;
        _hasError = false;
      });
    }).catchError((Object _) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.studioPalette;

    if (widget.isEncrypted &&
        (widget.password == null || widget.password!.isEmpty)) {
      return Container(
        decoration: BoxDecoration(
          color: palette.subtleSurface,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: palette.border),
        ),
        alignment: Alignment.center,
        child: Icon(
          Icons.lock_outline,
          size: 22,
          color: palette.crimson,
        ),
      );
    }

    final bytes = _bytes;
    if (bytes != null && bytes.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Container(
          color: Colors.white,
          alignment: Alignment.center,
          child: Image.memory(
            bytes,
            fit: widget.fit,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => _PlaceholderSheet(
              palette: palette,
              borderRadius: widget.borderRadius,
              icon: Icons.picture_as_pdf_outlined,
            ),
          ),
        ),
      );
    }

    return _PlaceholderSheet(
      palette: palette,
      borderRadius: widget.borderRadius,
      icon: _hasError
          ? Icons.broken_image_outlined
          : Icons.picture_as_pdf_outlined,
    );
  }
}

class _PlaceholderSheet extends StatelessWidget {
  const _PlaceholderSheet({
    required this.palette,
    required this.borderRadius,
    required this.icon,
  });

  final StudioPalette palette;
  final double borderRadius;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.subtleSurface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: palette.border),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 22,
        color: palette.textMuted,
      ),
    );
  }
}
