import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../../core/native/native_pdf_models.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/document_filter_matrices.dart';
import '../../domain/quad_geometry.dart';

/// Output returned when the user taps `Apply` in [FourCornerCropEditorScreen].
@immutable
class CropEditorResult {
  const CropEditorResult({
    required this.cropQuad,
    required this.rotationQuarterTurns,
    required this.filter,
    required this.applyFilterToAll,
  });

  final NormalizedQuad cropQuad;
  final int rotationQuarterTurns;
  final ScanFilterMode filter;
  final bool applyFilterToAll;
}

/// Full-screen interactive 4-corner perspective crop & live document filter studio.
class FourCornerCropEditorScreen extends StatefulWidget {
  const FourCornerCropEditorScreen({
    super.key,
    required this.sourcePath,
    required this.initialQuad,
    required this.initialRotationQuarterTurns,
    required this.initialFilter,
  });

  final String sourcePath;
  final NormalizedQuad initialQuad;
  final int initialRotationQuarterTurns;
  final ScanFilterMode initialFilter;

  @override
  State<FourCornerCropEditorScreen> createState() =>
      _FourCornerCropEditorScreenState();
}

class _FourCornerCropEditorScreenState
    extends State<FourCornerCropEditorScreen> {
  static const double _handleTouchSize = 48.0;

  late NormalizedQuad _quad;
  late int _quarterTurns;
  late ScanFilterMode _filter;
  bool _applyFilterToAll = false;
  int? _activeDragCorner;

  @override
  void initState() {
    super.initState();
    _quad = widget.initialQuad;
    _quarterTurns = ((widget.initialRotationQuarterTurns % 4) + 4) % 4;
    _filter = widget.initialFilter;
  }

  String _filterLabel(AppLocalizations l10n, ScanFilterMode mode) {
    return switch (mode) {
      ScanFilterMode.original => l10n.filterOriginal,
      ScanFilterMode.crispBw => l10n.filterCrispBw,
      ScanFilterMode.magicContrast => l10n.filterMagicContrast,
      ScanFilterMode.grayscale => l10n.filterGrayscale,
    };
  }

  void _handleCornerPanUpdate(
    int cornerIndex,
    DragUpdateDetails details,
    Rect imageBounds,
  ) {
    if (imageBounds.width <= 1 || imageBounds.height <= 1) return;
    final currentCorner = _quad.corners[cornerIndex];
    final currentPx = Offset(
      imageBounds.left + currentCorner.dx * imageBounds.width,
      imageBounds.top + currentCorner.dy * imageBounds.height,
    );
    final nextPx = currentPx + details.delta;
    final candidateNorm = Offset(
      (nextPx.dx - imageBounds.left) / imageBounds.width,
      (nextPx.dy - imageBounds.top) / imageBounds.height,
    );
    setState(() {
      _activeDragCorner = cornerIndex;
      _quad = _quad.moveCorner(cornerIndex, candidateNorm);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.darkCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.darkCanvas,
        foregroundColor: AppColors.darkPrimaryText,
        leading: IconButton(
          key: const ValueKey<String>('crop_editor_cancel_button'),
          icon: const Icon(Icons.close),
          tooltip: l10n.actionCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n.cropEditorTitle,
          style: textTheme.titleMedium?.copyWith(
            color: AppColors.darkPrimaryText,
          ),
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: FilledButton(
              key: const ValueKey<String>('crop_editor_apply_button'),
              style: FilledButton.styleFrom(
                backgroundColor: palette.ctaPrimary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pop(
                  CropEditorResult(
                    cropQuad: _quad,
                    rotationQuarterTurns: _quarterTurns,
                    filter: _filter,
                    applyFilterToAll: _applyFilterToAll,
                  ),
                );
              },
              child: Text(l10n.cropApplyButton),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Main 4-Corner Perspective Canvas
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    // Use an aspect-balanced preview stage inside available bounds.
                    final isLandscapeTurn = _quarterTurns.isOdd;
                    final nominalSize = isLandscapeTurn
                        ? const Size(400, 300)
                        : const Size(300, 400);
                    final fitted = applyBoxFit(
                      BoxFit.contain,
                      nominalSize,
                      constraints.biggest,
                    );
                    final stageW = fitted.destination.width;
                    final stageH = fitted.destination.height;
                    final left = (constraints.maxWidth - stageW) / 2.0;
                    final top = (constraints.maxHeight - stageH) / 2.0;
                    final imageRect = Rect.fromLTWH(left, top, stageW, stageH);

                    final corners = _quad.corners;

                    return Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        // Filtered & rotated document image inside imageRect
                        Positioned.fromRect(
                          rect: imageRect,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: ColorFiltered(
                              colorFilter:
                                  DocumentFilterMatrices.forMode(_filter),
                              child: RotatedBox(
                                quarterTurns: _quarterTurns,
                                child: Image.file(
                                  File(widget.sourcePath),
                                  fit: BoxFit.fill,
                                  errorBuilder: (_, _, _) => Container(
                                    color: AppColors.darkSurface,
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.description_outlined,
                                      size: 48,
                                      color: AppColors.darkMutedText,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Scrim, crimson quad polygon, and alignment grid overlay
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: PerspectiveQuadPainter(
                                imageRect: imageRect,
                                quad: _quad,
                                strokeColor: palette.crimson,
                                showGrid: _activeDragCorner != null,
                              ),
                            ),
                          ),
                        ),

                        // Live Precision Coordinate Readout Pill while dragging
                        if (_activeDragCorner != null)
                          Positioned(
                            top: 6,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.darkSurface
                                      .withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.darkBorder,
                                  ),
                                ),
                                child: Text(
                                  'X ${(corners[_activeDragCorner!].dx * 100).toStringAsFixed(0)}% • '
                                  'Y ${(corners[_activeDragCorner!].dy * 100).toStringAsFixed(0)}%',
                                  style: (textTheme.labelSmall ??
                                          const TextStyle())
                                      .tabular
                                      .copyWith(
                                        color: AppColors.darkPrimaryText,
                                      ),
                                ),
                              ),
                            ),
                          ),

                        // 4 Accessible 48x48 Corner Drag Handles
                        for (var idx = 0; idx < 4; idx++)
                          Positioned(
                            left: imageRect.left +
                                corners[idx].dx * imageRect.width -
                                (_handleTouchSize / 2.0),
                            top: imageRect.top +
                                corners[idx].dy * imageRect.height -
                                (_handleTouchSize / 2.0),
                            width: _handleTouchSize,
                            height: _handleTouchSize,
                            child: GestureDetector(
                              key: ValueKey<String>('crop_handle_$idx'),
                              behavior: HitTestBehavior.opaque,
                              onPanStart: (_) {
                                setState(() => _activeDragCorner = idx);
                              },
                              onPanUpdate: (details) => _handleCornerPanUpdate(
                                idx,
                                details,
                                imageRect,
                              ),
                              onPanEnd: (_) {
                                setState(() => _activeDragCorner = null);
                              },
                              onPanCancel: () {
                                setState(() => _activeDragCorner = null);
                              },
                              child: Center(
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _activeDragCorner == idx
                                        ? palette.crimson
                                        : Colors.white,
                                    border: Border.all(
                                      color: palette.crimson,
                                      width: 2.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),

            // Bottom Precision Filter & Geometry Dock
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.darkSurface,
                border: Border(
                  top: BorderSide(color: AppColors.darkBorder),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        for (final mode in ScanFilterMode.values)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: ChoiceChip(
                              key: ValueKey<String>(
                                'crop_filter_${mode.wireKey}',
                              ),
                              label: Text(_filterLabel(l10n, mode)),
                              selected: _filter == mode,
                              onSelected: (_) {
                                setState(() => _filter = mode);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      FilterChip(
                        key: const ValueKey<String>(
                          'crop_apply_filter_all_toggle',
                        ),
                        label: Text(l10n.filterApplyToAll),
                        selected: _applyFilterToAll,
                        onSelected: (value) {
                          setState(() => _applyFilterToAll = value);
                        },
                      ),
                      OutlinedButton.icon(
                        key: const ValueKey<String>('crop_rotate_90_button'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.darkPrimaryText,
                          side: const BorderSide(color: AppColors.darkBorder),
                        ),
                        onPressed: () {
                          setState(() {
                            _quarterTurns = (_quarterTurns + 1) % 4;
                          });
                        },
                        icon: const Icon(Icons.rotate_right, size: 18),
                        label: Text(l10n.cropRotate90),
                      ),
                      OutlinedButton.icon(
                        key: const ValueKey<String>('crop_reset_quad_button'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.darkPrimaryText,
                          side: const BorderSide(color: AppColors.darkBorder),
                        ),
                        onPressed: () {
                          setState(() {
                            _quad = const NormalizedQuad.full();
                          });
                        },
                        icon: const Icon(Icons.crop_free, size: 18),
                        label: Text(l10n.cropResetFullPage),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vector painter rendering the scrim, crimson perspective quad, and 3×3 grid.
class PerspectiveQuadPainter extends CustomPainter {
  const PerspectiveQuadPainter({
    required this.imageRect,
    required this.quad,
    required this.strokeColor,
    required this.showGrid,
  });

  final Rect imageRect;
  final NormalizedQuad quad;
  final Color strokeColor;
  final bool showGrid;

  Offset _toCanvas(Offset norm) {
    return Offset(
      imageRect.left + norm.dx * imageRect.width,
      imageRect.top + norm.dy * imageRect.height,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (imageRect.isEmpty) return;

    final tl = _toCanvas(quad.topLeft);
    final tr = _toCanvas(quad.topRight);
    final br = _toCanvas(quad.bottomRight);
    final bl = _toCanvas(quad.bottomLeft);

    final quadPath = Path()
      ..moveTo(tl.dx, tl.dy)
      ..lineTo(tr.dx, tr.dy)
      ..lineTo(br.dx, br.dy)
      ..lineTo(bl.dx, bl.dy)
      ..close();

    // Outside dark scrim inside imageRect
    final scrimPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(imageRect)
      ..addPath(quadPath, Offset.zero);
    canvas.drawPath(
      scrimPath,
      Paint()
        ..color = const Color(0x88000000)
        ..style = PaintingStyle.fill,
    );

    if (showGrid) {
      final gridPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      for (var step = 1; step <= 2; step++) {
        final t = step / 3.0;
        canvas.drawLine(
          Offset.lerp(tl, tr, t)!,
          Offset.lerp(bl, br, t)!,
          gridPaint,
        );
        canvas.drawLine(
          Offset.lerp(tl, bl, t)!,
          Offset.lerp(tr, br, t)!,
          gridPaint,
        );
      }
    }

    // Crisp outer white halo + inner crimson stroke for universal contrast
    canvas.drawPath(
      quadPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      quadPath,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant PerspectiveQuadPainter oldDelegate) {
    return oldDelegate.imageRect != imageRect ||
        oldDelegate.quad != quad ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.showGrid != showGrid;
  }
}
