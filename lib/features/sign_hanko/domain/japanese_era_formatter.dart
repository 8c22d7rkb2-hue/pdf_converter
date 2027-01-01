/// Calendar representation modes for `日付印` (Hizukein) business date seals.
enum HankoDateCalendarMode {
  gregorian,
  reiwa,
}

/// Formats business stamp dates in Gregorian (`YYYY.MM.DD`) or Japanese Imperial
/// Era (`令和` Reiwa / `平成` Heisei fallback) notation.
abstract final class JapaneseEraFormatter {
  static final DateTime _reiwaStart = DateTime(2019, 5, 1);
  static final DateTime _heiseiStart = DateTime(1989, 1, 8);

  static String format(DateTime date, HankoDateCalendarMode mode) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final yyyy = normalizedDate.year.toString().padLeft(4, '0');
    final mm = normalizedDate.month.toString().padLeft(2, '0');
    final dd = normalizedDate.day.toString().padLeft(2, '0');

    if (mode == HankoDateCalendarMode.gregorian) {
      return '$yyyy.$mm.$dd';
    }

    // Reiwa Era: 2019-05-01 and onward (year - 2018; year 1 -> 令和元).
    if (!normalizedDate.isBefore(_reiwaStart)) {
      final reiwaYear = normalizedDate.year - 2018;
      final yearLabel = reiwaYear == 1 ? '元' : '$reiwaYear';
      return '令和$yearLabel.$mm.$dd';
    }

    // Heisei Era fallback: 1989-01-08 .. 2019-04-30 (year - 1988; year 1 -> 平成元).
    if (!normalizedDate.isBefore(_heiseiStart)) {
      final heiseiYear = normalizedDate.year - 1988;
      final yearLabel = heiseiYear == 1 ? '元' : '$heiseiYear';
      return '平成$yearLabel.$mm.$dd';
    }

    // Pre-Heisei fallback.
    return '$yyyy.$mm.$dd';
  }
}
