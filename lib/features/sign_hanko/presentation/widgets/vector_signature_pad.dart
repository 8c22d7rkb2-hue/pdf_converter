import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/saved_stamps_repository.dart';
import '../../domain/signature_stroke_model.dart';
import '../../services/stamp_rasterizer.dart';

/// Returned by [VectorSignaturePadSheet] or `HankoGeneratorSheet` when a user
/// finishes crafting a stamp to place onto the active PDF page.
@immutable
class PlacedStampCreationResult {
  const PlacedStampCreationResult({
    required this.kind,
    required this.label,
    required this.pngBytes,
    required this.aspectRatio,
  });

  final SavedStampKind kind;
  final String label;
  final Uint8List pngBytes;
  final double aspectRatio;
}

/// Interactive velocity-simulated quadratic-Bezier Handwritten Signature Sheet.
class VectorSignaturePadSheet extends ConsumerStatefulWidget {
  const VectorSignaturePadSheet({super.key});

  static Future<PlacedStampCreationResult?> show(BuildContext context) {
    return showModalBottomSheet<PlacedStampCreationResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const VectorSignaturePadSheet(),
    );
  }

  @override
  ConsumerState<VectorSignaturePadSheet> createState() =>
      _VectorSignaturePadSheetState();
}

class _VectorSignaturePadSheetState
    extends ConsumerState<VectorSignaturePadSheet> {
  final List<SignatureStroke> _completedStrokes = <SignatureStroke>[];
  List<SignatureStrokePoint> _activePoints = <SignatureStrokePoint>[];
  SignatureInkColor _inkColor = SignatureInkColor.inkBlack;
  SignatureNibWeight _nibWeight = SignatureNibWeight.medium;
  bool _saveForFutureReuse = true;
  bool _isRasterizing = false;

  bool get _hasAnyStrokes =>
      _completedStrokes.isNotEmpty || _activePoints.isNotEmpty;

  List<SignatureStroke> get _allStrokes => <SignatureStroke>[
        ..._completedStrokes,
        if (_activePoints.isNotEmpty)
          SignatureStroke(
            points: List<SignatureStrokePoint>.unmodifiable(_activePoints),
            inkColor: _inkColor,
            nibWeight: _nibWeight,
          ),
      ];

  void _handlePanStart(DragStartDetails details) {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    setState(() {
      _activePoints = <SignatureStrokePoint>[
        SignatureStrokePoint(
          x: details.localPosition.dx,
          y: details.localPosition.dy,
          timestampMs: nowMs,
        ),
      ];
    });
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    setState(() {
      _activePoints = <SignatureStrokePoint>[
        ..._activePoints,
        SignatureStrokePoint(
          x: details.localPosition.dx,
          y: details.localPosition.dy,
          timestampMs: nowMs,
        ),
      ];
    });
  }

  void _handlePanEnd(DragEndDetails details) {
    if (_activePoints.isEmpty) return;
    setState(() {
      _completedStrokes.add(
        SignatureStroke(
          points: List<SignatureStrokePoint>.unmodifiable(_activePoints),
          inkColor: _inkColor,
          nibWeight: _nibWeight,
        ),
      );
      _activePoints = <SignatureStrokePoint>[];
    });
  }

  void _undoLastStroke() {
    if (_activePoints.isNotEmpty) {
      setState(() => _activePoints = <SignatureStrokePoint>[]);
      return;
    }
    if (_completedStrokes.isNotEmpty) {
      setState(() => _completedStrokes.removeLast());
    }
  }

  void _clearCanvas() {
    setState(() {
      _completedStrokes.clear();
      _activePoints = <SignatureStrokePoint>[];
    });
  }

  Future<void> _confirmAndPlace() async {
    final strokes = _allStrokes;
    if (strokes.isEmpty || _isRasterizing) return;

    setState(() => _isRasterizing = true);
    try {
      final defaultLabel = AppLocalizations.of(context).defaultSignatureStampLabel;
      final rasterizer = ref.read(stampRasterizerProvider);
      final rasterized = await rasterizer.rasterizeSignature(strokes);

      if (_saveForFutureReuse) {
        final stampsRepo = ref.read(savedStampsRepositoryProvider);
        await stampsRepo.saveStamp(
          kind: SavedStampKind.signature,
          label: defaultLabel,
          pngBytes: rasterized.pngBytes,
          aspectRatio: rasterized.aspectRatio,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(
          PlacedStampCreationResult(
            kind: SavedStampKind.signature,
            label: defaultLabel,
            pngBytes: rasterized.pngBytes,
            aspectRatio: rasterized.aspectRatio,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRasterizing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.studioPalette;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: 6,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    l10n.signaturePadTitle,
                    style: textTheme.titleMedium,
                  ),
                  TextButton.icon(
                    key: const ValueKey<String>('sig_undo_button'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: _hasAnyStrokes ? _undoLastStroke : null,
                    icon: const Icon(Icons.undo, size: 17),
                    label: Text(l10n.actionUndo),
                  ),
                  TextButton.icon(
                    key: const ValueKey<String>('sig_clear_button'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: _hasAnyStrokes ? _clearCanvas : null,
                    icon: const Icon(Icons.delete_sweep_outlined, size: 17),
                    label: Text(l10n.actionClear),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Signature Drawing Canvas
              Container(
                height: 196,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: palette.border, width: 1.4),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: GestureDetector(
                    key: const ValueKey<String>('vector_signature_canvas'),
                    behavior: HitTestBehavior.opaque,
                    onPanStart: _handlePanStart,
                    onPanUpdate: _handlePanUpdate,
                    onPanEnd: _handlePanEnd,
                    child: CustomPaint(
                      painter: _SignaturePadPainter(
                        strokes: _allStrokes,
                        guideColor: palette.border,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Ink Color Selector
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  _buildInkColorChip(
                    key: const ValueKey<String>('sig_color_inkBlack'),
                    color: SignatureInkColor.inkBlack,
                    label: l10n.inkColorBlack,
                  ),
                  _buildInkColorChip(
                    key: const ValueKey<String>('sig_color_executiveNavy'),
                    color: SignatureInkColor.executiveNavy,
                    label: l10n.inkColorNavy,
                  ),
                  _buildInkColorChip(
                    key: const ValueKey<String>('sig_color_vermilionRed'),
                    color: SignatureInkColor.vermilionRed,
                    label: l10n.inkColorVermilion,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Nib Weight Selector
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  ChoiceChip(
                    key: const ValueKey<String>('sig_weight_fine'),
                    label: Text(l10n.nibWeightFine),
                    selected: _nibWeight == SignatureNibWeight.fine,
                    onSelected: (_) =>
                        setState(() => _nibWeight = SignatureNibWeight.fine),
                  ),
                  ChoiceChip(
                    key: const ValueKey<String>('sig_weight_medium'),
                    label: Text(l10n.nibWeightMedium),
                    selected: _nibWeight == SignatureNibWeight.medium,
                    onSelected: (_) =>
                        setState(() => _nibWeight = SignatureNibWeight.medium),
                  ),
                  ChoiceChip(
                    key: const ValueKey<String>('sig_weight_bold'),
                    label: Text(l10n.nibWeightBold),
                    selected: _nibWeight == SignatureNibWeight.bold,
                    onSelected: (_) =>
                        setState(() => _nibWeight = SignatureNibWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              SwitchListTile.adaptive(
                key: const ValueKey<String>('sig_save_reuse_toggle'),
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  l10n.saveToStampsToggle,
                  style: textTheme.bodyMedium,
                ),
                value: _saveForFutureReuse,
                onChanged: (v) => setState(() => _saveForFutureReuse = v),
              ),
              const SizedBox(height: 10),

              FilledButton.icon(
                key: const ValueKey<String>('sig_place_on_page_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: palette.ctaPrimary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                onPressed:
                    (_hasAnyStrokes && !_isRasterizing) ? _confirmAndPlace : null,
                icon: const Icon(Icons.draw_outlined, size: 19),
                label: Text(l10n.placeOnDocumentButton),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInkColorChip({
    required Key key,
    required SignatureInkColor color,
    required String label,
  }) {
    final selected = _inkColor == color;
    return ChoiceChip(
      key: key,
      avatar: CircleAvatar(
        radius: 7,
        backgroundColor: color.color,
      ),
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _inkColor = color),
    );
  }
}

class _SignaturePadPainter extends CustomPainter {
  const _SignaturePadPainter({
    required this.strokes,
    required this.guideColor,
  });

  final List<SignatureStroke> strokes;
  final Color guideColor;

  @override
  void paint(Canvas canvas, Size size) {
    final baselineY = size.height * 0.76;
    final baselinePaint = Paint()
      ..color = guideColor
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(20, baselineY),
      Offset(size.width - 20, baselineY),
      baselinePaint,
    );

    StampRasterizer.paintSignatureStrokesOnCanvas(
      canvas: canvas,
      strokes: strokes,
    );
  }

  @override
  bool shouldRepaint(covariant _SignaturePadPainter oldDelegate) {
    return oldDelegate.strokes != strokes;
  }
}
