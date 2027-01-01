import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_converter/core/native/native_pdf_models.dart';
import 'package:pdf_converter/features/scan_to_pdf/domain/document_filter_matrices.dart';
import 'package:pdf_converter/features/scan_to_pdf/domain/quad_geometry.dart';

void main() {
  group('NormalizedQuad 4-corner perspective geometry & convexity guards', () {
    test('NormalizedQuad.full() matches fullPageQuad and round-trips cleanly', () {
      const full = NormalizedQuad.full();
      expect(full.isFullFrame, isTrue);
      expect(full.corners.length, 4);

      final points = full.toNormalizedPoints();
      expect(points, equals(NormalizedPoint.fullPageQuad));

      final spec = SourceImagePageSpec(
        sourcePath: '/tmp/page1.png',
        cropQuadNormalized: points,
      );
      final restored =
          NormalizedQuad.fromNormalizedPoints(spec.cropQuadNormalized);
      expect(restored, equals(full));
      expect(restored.isFullFrame, isTrue);
    });

    test('Moving corners within legal document bounds updates coordinates accurately', () {
      const start = NormalizedQuad.full();
      final moved = start
          .moveCorner(0, const Offset(0.08, 0.10))
          .moveCorner(1, const Offset(0.92, 0.07))
          .moveCorner(2, const Offset(0.94, 0.91))
          .moveCorner(3, const Offset(0.06, 0.93));

      expect(moved.isFullFrame, isFalse);
      expect(moved.topLeft.dx, closeTo(0.08, 1e-6));
      expect(moved.topLeft.dy, closeTo(0.10, 1e-6));
      expect(moved.topRight.dx, closeTo(0.92, 1e-6));
      expect(moved.bottomRight.dy, closeTo(0.91, 1e-6));
      expect(moved.bottomLeft.dx, closeTo(0.06, 1e-6));
      expect(NormalizedQuad.isValidConvexClockwise(moved.corners), isTrue);
    });

    test('Rejects/clamps inverted bowtie or concave drags so quad stays strictly convex', () {
      const start = NormalizedQuad.full();

      // Attempt to drag topLeft (0,0) past bottomRight (1,1) -> self-intersection
      final draggedPastDiagonal = start.moveCorner(0, const Offset(0.98, 0.98));
      expect(
        NormalizedQuad.isValidConvexClockwise(draggedPastDiagonal.corners),
        isTrue,
      );
      expect(draggedPastDiagonal.topLeft.dx, lessThan(0.92));
      expect(draggedPastDiagonal.topLeft.dy, lessThan(0.92));

      // Attempt to drag topRight (1,0) across topLeft to (-0.5, 0.5) -> bowtie
      final bowtieAttempt = start.moveCorner(1, const Offset(-0.5, 0.5));
      expect(
        NormalizedQuad.isValidConvexClockwise(bowtieAttempt.corners),
        isTrue,
      );
      expect(
        (bowtieAttempt.topRight - bowtieAttempt.topLeft).distance,
        greaterThanOrEqualTo(NormalizedQuad.minEdgeLength),
      );
    });
  });

  group('DocumentFilterMatrices 4-mode preview matrices', () {
    test('Produces valid finite 20-element 4x5 matrices and ColorFilters for all modes', () {
      for (final mode in ScanFilterMode.values) {
        final matrix = DocumentFilterMatrices.matrixForMode(mode);
        expect(
          matrix.length,
          20,
          reason: '${mode.name} matrix must contain 20 elements',
        );
        expect(matrix.every((v) => v.isFinite), isTrue);
        expect(DocumentFilterMatrices.forMode(mode), isNotNull);
      }
      expect(
        DocumentFilterMatrices.matrixForMode(ScanFilterMode.original),
        equals(DocumentFilterMatrices.originalMatrix),
      );
      expect(
        DocumentFilterMatrices.matrixForMode(ScanFilterMode.crispBw),
        isNot(equals(DocumentFilterMatrices.originalMatrix)),
      );
    });
  });
}
