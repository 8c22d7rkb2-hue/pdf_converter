import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'japanese_era_formatter.dart';

/// Authentic Japanese Hanko vermilion (`朱色`) from `SPEC_LOCK.md` Section 5.
const Color hankoVermilion = Color(0xFFD73327);

/// Offline bundled Noto Serif JP Bold font family strictly for seal carving.
const String kanjiSealFontFamily = 'KanjiSealSerif';

/// 3 traditional Japanese electronic seal (`電子印鑑`) styles.
enum HankoStyle {
  /// `丸印` — Personal circular seal (1–4 vertical characters).
  maruin,

  /// `日付印` — 3-band business approval & date seal (`YYYY.MM.DD` / `令和N.MM.DD`).
  hizukein,

  /// `角印` — Square company & workflow stamp (`済`, `承認`, `検収`, `秘`, `至急` or company name).
  kakuin,
}

/// 1-tap Japanese office workflow presets for `角印` (`HankoStyle.kakuin`).
enum KakuinWorkflowPreset {
  completed('済'),
  approved('承認'),
  inspected('検収'),
  confidential('秘'),
  urgent('至急');

  const KakuinWorkflowPreset(this.kanji);
  final String kanji;
}

/// Immutable specification for rendering any of the 3 Japanese Hanko styles.
@immutable
class HankoSealSpec {
  HankoSealSpec({
    this.style = HankoStyle.maruin,
    this.maruinText = '佐藤',
    this.hizukeinTopText = '営業部',
    this.hizukeinBottomText = '田中',
    DateTime? hizukeinDate,
    this.calendarMode = HankoDateCalendarMode.reiwa,
    this.hizukeinRoundedSquare = false,
    this.kakuinText = '承認',
  }) : hizukeinDate = hizukeinDate ?? DateTime(2026, 4, 1);

  static const int exportCanvasDimensionPx = 512;

  final HankoStyle style;
  final String maruinText;
  final String hizukeinTopText;
  final String hizukeinBottomText;
  final DateTime hizukeinDate;
  final HankoDateCalendarMode calendarMode;
  final bool hizukeinRoundedSquare;
  final String kakuinText;

  Color get inkColor => hankoVermilion;
  String get fontFamily => kanjiSealFontFamily;

  /// Sanitized `丸印` characters (1–4 non-whitespace characters, defaulting to `'佐藤'`).
  List<String> get effectiveMaruinChars {
    final chars = _graphemeChars(maruinText.replaceAll(RegExp(r'\s+'), ''));
    if (chars.isEmpty) {
      return const <String>['佐', '藤'];
    }
    return chars.take(4).toList(growable: false);
  }

  /// Traditional `丸印` column layout ordered right-to-left:
  /// - 1–3 chars: single centered vertical column (`縦書き` top-to-bottom).
  /// - 4 chars: traditional 2×2 right-to-left columns (`[右上, 右下]`, `[左上, 左下]`).
  List<List<String>> get maruinColumnsRightToLeft {
    final chars = effectiveMaruinChars;
    if (chars.length <= 3) {
      return <List<String>>[chars];
    }
    return <List<String>>[
      <String>[chars[0], chars[1]], // Right column: top-right -> bottom-right
      <String>[chars[2], chars[3]], // Left column: top-left -> bottom-left
    ];
  }

  static final RegExp _cjkCharPattern = RegExp(
    r'[\u3040-\u30FF\u3400-\u9FFF\uAC00-\uD7AF]',
  );

  /// Sanitized top band text for `日付印` (1–6 CJK chars or 1–12 alphabetic chars, defaults to `'営業部'`).
  String get effectiveHizukeinTopText {
    final trimmed = hizukeinTopText.trim();
    final chars = _graphemeChars(trimmed);
    if (chars.isEmpty) return '営業部';
    final cap = _cjkCharPattern.hasMatch(trimmed) ? 6 : 12;
    return chars.take(cap).join();
  }

  /// Sanitized bottom band text for `日付印` (1–6 CJK chars or 1–12 alphabetic chars, defaults to `'田中'`).
  String get effectiveHizukeinBottomText {
    final trimmed = hizukeinBottomText.trim();
    final chars = _graphemeChars(trimmed);
    if (chars.isEmpty) return '田中';
    final cap = _cjkCharPattern.hasMatch(trimmed) ? 6 : 12;
    return chars.take(cap).join();
  }

  /// Formatted center date band (`YYYY.MM.DD` or `令和N.MM.DD`).
  String get formattedHizukeinDate =>
      JapaneseEraFormatter.format(hizukeinDate, calendarMode);

  /// Sanitized `角印` characters (1–12 non-whitespace characters, defaults to `'承認'`).
  List<String> get effectiveKakuinChars {
    final chars = _graphemeChars(kakuinText.replaceAll(RegExp(r'\s+'), ''));
    if (chars.isEmpty) {
      return const <String>['承', '認'];
    }
    return chars.take(12).toList(growable: false);
  }

  /// Traditional `角印` right-to-left vertical columns (`1`, `2`, or `3` columns):
  /// - 1–3 chars -> 1 column
  /// - 4–8 chars -> 2 columns (right column first, then left column)
  /// - 9–12 chars -> 3 columns (right -> middle -> left)
  List<List<String>> get kakuinColumnsRightToLeft {
    final chars = effectiveKakuinChars;
    final count = chars.length;
    if (count <= 3) {
      return <List<String>>[chars];
    }
    final columnCount = count <= 8 ? 2 : 3;
    final rowsPerCol = (count / columnCount).ceil();
    final columns = <List<String>>[];
    for (var col = 0; col < columnCount; col++) {
      final start = col * rowsPerCol;
      if (start >= count) break;
      final end = (start + rowsPerCol) > count ? count : (start + rowsPerCol);
      columns.add(chars.sublist(start, end));
    }
    return columns;
  }

  /// Short human label used when saving to the reusable stamps drawer.
  String get displaySummaryLabel {
    return switch (style) {
      HankoStyle.maruin => effectiveMaruinChars.join(),
      HankoStyle.hizukein =>
        '$effectiveHizukeinTopText • $formattedHizukeinDate',
      HankoStyle.kakuin => effectiveKakuinChars.join(),
    };
  }

  HankoSealSpec copyWith({
    HankoStyle? style,
    String? maruinText,
    String? hizukeinTopText,
    String? hizukeinBottomText,
    DateTime? hizukeinDate,
    HankoDateCalendarMode? calendarMode,
    bool? hizukeinRoundedSquare,
    String? kakuinText,
  }) {
    return HankoSealSpec(
      style: style ?? this.style,
      maruinText: maruinText ?? this.maruinText,
      hizukeinTopText: hizukeinTopText ?? this.hizukeinTopText,
      hizukeinBottomText: hizukeinBottomText ?? this.hizukeinBottomText,
      hizukeinDate: hizukeinDate ?? this.hizukeinDate,
      calendarMode: calendarMode ?? this.calendarMode,
      hizukeinRoundedSquare:
          hizukeinRoundedSquare ?? this.hizukeinRoundedSquare,
      kakuinText: kakuinText ?? this.kakuinText,
    );
  }

  static List<String> _graphemeChars(String input) {
    return input.runes.map(String.fromCharCode).toList(growable: false);
  }
}
