import 'package:flutter/foundation.dart';

/// Typed validation errors returned by [PageRangeParser].
enum PageRangeErrorCode {
  emptyInput,
  invalidToken,
  reversedRange,
  outOfBounds,
}

/// Parsed 0-based ordered unique page indices or a structured validation error.
@immutable
class PageRangeParseResult {
  const PageRangeParseResult.success(this.pageIndicesZeroBased) : error = null;
  const PageRangeParseResult.failure(this.error)
      : pageIndicesZeroBased = const <int>[];

  final List<int> pageIndicesZeroBased;
  final PageRangeErrorCode? error;

  bool get isValid => error == null && pageIndicesZeroBased.isNotEmpty;
}

/// Parses 1-based human page expressions such as `"1-3, 5, 8-10"` (supporting
/// ASCII `,`, Japanese `、`, and Arabic `،` separators).
abstract final class PageRangeParser {
  static PageRangeParseResult parse(
    String expression, {
    required int maxPageCount,
  }) {
    if (maxPageCount <= 0) {
      return const PageRangeParseResult.failure(PageRangeErrorCode.outOfBounds);
    }

    final normalized = expression
        .replaceAll('、', ',')
        .replaceAll('،', ',')
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('－', '-')
        .trim();

    if (normalized.isEmpty) {
      return const PageRangeParseResult.failure(PageRangeErrorCode.emptyInput);
    }

    final rawSegments = normalized.split(',');
    final uniqueZeroBased = <int>{};

    for (final rawSeg in rawSegments) {
      final segment = rawSeg.trim();
      if (segment.isEmpty) {
        return const PageRangeParseResult.failure(
          PageRangeErrorCode.invalidToken,
        );
      }

      if (segment.contains('-')) {
        final parts = segment.split('-');
        if (parts.length != 2) {
          return const PageRangeParseResult.failure(
            PageRangeErrorCode.invalidToken,
          );
        }
        final start = int.tryParse(parts[0].trim());
        final end = int.tryParse(parts[1].trim());
        if (start == null || end == null) {
          return const PageRangeParseResult.failure(
            PageRangeErrorCode.invalidToken,
          );
        }
        if (start < 1 ||
            end < 1 ||
            start > maxPageCount ||
            end > maxPageCount) {
          return const PageRangeParseResult.failure(
            PageRangeErrorCode.outOfBounds,
          );
        }
        if (start > end) {
          return const PageRangeParseResult.failure(
            PageRangeErrorCode.reversedRange,
          );
        }
        for (var p = start; p <= end; p++) {
          uniqueZeroBased.add(p - 1);
        }
      } else {
        final single = int.tryParse(segment);
        if (single == null) {
          return const PageRangeParseResult.failure(
            PageRangeErrorCode.invalidToken,
          );
        }
        if (single < 1 || single > maxPageCount) {
          return const PageRangeParseResult.failure(
            PageRangeErrorCode.outOfBounds,
          );
        }
        uniqueZeroBased.add(single - 1);
      }
    }

    if (uniqueZeroBased.isEmpty) {
      return const PageRangeParseResult.failure(PageRangeErrorCode.emptyInput);
    }

    return PageRangeParseResult.success(
      uniqueZeroBased.toList(growable: false),
    );
  }
}
