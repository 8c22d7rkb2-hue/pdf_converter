import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_converter/app.dart';
import 'package:pdf_converter/core/config/app_legal_config.dart';
import 'package:pdf_converter/core/monetization/free_quota_hook.dart';
import 'package:pdf_converter/core/native/mock_native_pdf_platform.dart';
import 'package:pdf_converter/core/native/native_pdf_models.dart';
import 'package:pdf_converter/core/native/native_pdf_platform.dart';
import 'package:pdf_converter/core/settings/app_preferences_controller.dart';
import 'package:pdf_converter/core/theme/app_theme.dart';
import 'package:pdf_converter/features/compressor/presentation/pdf_compressor_screen.dart';
import 'package:pdf_converter/features/library/data/document_library_repository.dart';
import 'package:pdf_converter/features/library/data/library_database.dart';
import 'package:pdf_converter/features/merge_split/presentation/merge_split_studio_screen.dart';
import 'package:pdf_converter/features/pdf_to_images/presentation/pdf_to_images_screen.dart';
import 'package:pdf_converter/features/scan_to_pdf/domain/quad_geometry.dart';
import 'package:pdf_converter/features/scan_to_pdf/presentation/scan_to_pdf_studio_screen.dart';
import 'package:pdf_converter/features/scan_to_pdf/presentation/widgets/four_corner_crop_editor.dart';
import 'package:pdf_converter/features/sign_hanko/data/saved_stamps_repository.dart';
import 'package:pdf_converter/features/sign_hanko/domain/hanko_seal_spec.dart';
import 'package:pdf_converter/features/sign_hanko/domain/japanese_era_formatter.dart';
import 'package:pdf_converter/features/sign_hanko/domain/signature_stroke_model.dart';
import 'package:pdf_converter/features/sign_hanko/presentation/sign_hanko_studio_screen.dart';
import 'package:pdf_converter/features/sign_hanko/presentation/widgets/hanko_seal_painter.dart';
import 'package:pdf_converter/features/vault/services/vault_auth_service.dart';
import 'package:pdf_converter/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'screenshot_studio_locales.dart';

const List<String> kStudioFontFallbacks = <String>[
  'PlusJakartaSans',
  'IBMPlexSansArabic',
  'NotoSansJP',
  'NotoSansKR',
  'MicrosoftJhengHei',
  'Inter',
  'SegoeUI',
  'Segoe UI Emoji',
  'Roboto',
];

const List<String> kAndroidSlideSlugs = <String>[
  '01_bento_pdf_studio_hero',
  '02_camera_scan_photo_to_pdf',
  '03_smart_2mb_compressor',
  '04_signature_hanko_stamps',
  '05_merge_split_page_organizer',
  '06_four_corner_crop_filters',
  '07_home_screen_pdf_widgets',
  '08_dark_mode_biometric_vault',
];

const List<String> kIosSlideSlugs = <String>[
  '01_bento_pdf_studio_hero',
  '02_camera_heic_to_pdf',
  '03_smart_2mb_compressor',
  '04_signature_hanko_stamps',
  '05_merge_split_page_organizer',
  '06_four_corner_crop_filters',
  '07_high_dpi_pdf_to_images',
  '08_dark_mode_faceid_vault',
];

class StudioSlideVisualTheme {
  const StudioSlideVisualTheme({
    required this.isDarkCanvas,
    required this.isDarkInnerApp,
    required this.bgTop,
    required this.bgBottom,
    required this.primaryInk,
    required this.accentInk,
    required this.ribbonGlow,
  });

  final bool isDarkCanvas;
  final bool isDarkInnerApp;
  final Color bgTop;
  final Color bgBottom;
  final Color primaryInk;
  final Color accentInk;
  final Color ribbonGlow;
}

const List<StudioSlideVisualTheme> kSlideThemes = <StudioSlideVisualTheme>[
  // 01: Rich Crimson-Obsidian Hero Dark Canvas (white + luminous warm gold/coral)
  StudioSlideVisualTheme(
    isDarkCanvas: true,
    isDarkInnerApp: false,
    bgTop: Color(0xFF160306),
    bgBottom: Color(0xFF3A0911),
    primaryInk: Color(0xFFFFFFFF),
    accentInk: Color(0xFFFFB86C),
    ribbonGlow: Color(0xFFF87171),
  ),
  // 02: Warm Alabaster-Rose Light Studio Canvas (connected panoramically with 01)
  StudioSlideVisualTheme(
    isDarkCanvas: false,
    isDarkInnerApp: false,
    bgTop: Color(0xFFFCF5F5),
    bgBottom: Color(0xFFF3E1E3),
    primaryInk: Color(0xFF0F172A),
    accentInk: Color(0xFFC81E1E),
    ribbonGlow: Color(0xFFDC2626),
  ),
  // 03: Crisp Mint-Alabaster Light Canvas (< 2 MB Portal Smart Compressor)
  StudioSlideVisualTheme(
    isDarkCanvas: false,
    isDarkInnerApp: false,
    bgTop: Color(0xFFF1FAF6),
    bgBottom: Color(0xFFDCEFE6),
    primaryInk: Color(0xFF0F172A),
    accentInk: Color(0xFF047857),
    ribbonGlow: Color(0xFF10B981),
  ),
  // 04: Warm Washi-Ivory Vermilion Light Canvas (Signature & Japanese Hanko)
  StudioSlideVisualTheme(
    isDarkCanvas: false,
    isDarkInnerApp: false,
    bgTop: Color(0xFFFCF7F2),
    bgBottom: Color(0xFFF2E3D6),
    primaryInk: Color(0xFF0F172A),
    accentInk: Color(0xFFC92A1D),
    ribbonGlow: Color(0xFFD73327),
  ),
  // 05: Cool Indigo-Slate Mist Light Canvas (Merge, Split & Rotate)
  StudioSlideVisualTheme(
    isDarkCanvas: false,
    isDarkInnerApp: false,
    bgTop: Color(0xFFF1F4FC),
    bgBottom: Color(0xFFDDE5F7),
    primaryInk: Color(0xFF0F172A),
    accentInk: Color(0xFF3730A3),
    ribbonGlow: Color(0xFF4F46E5),
  ),
  // 06: Deep Midnight-Slate Dark Canvas (4-Corner Perspective Crop Editor)
  StudioSlideVisualTheme(
    isDarkCanvas: true,
    isDarkInnerApp: true,
    bgTop: Color(0xFF070B16),
    bgBottom: Color(0xFF151F38),
    primaryInk: Color(0xFFFFFFFF),
    accentInk: Color(0xFF5CE1FF),
    ribbonGlow: Color(0xFF38BDF8),
  ),
  // 07: Warm Champagne Titanium Light Canvas (Android Widgets / iOS 300 DPI Images)
  StudioSlideVisualTheme(
    isDarkCanvas: false,
    isDarkInnerApp: false,
    bgTop: Color(0xFFF5F3EC),
    bgBottom: Color(0xFFE5E0D2),
    primaryInk: Color(0xFF0F172A),
    accentInk: Color(0xFFB91C1C),
    ribbonGlow: Color(0xFFDC2626),
  ),
  // 08: Sleek Obsidian Dark Mode Studio Canvas (Biometric Private Vault)
  StudioSlideVisualTheme(
    isDarkCanvas: true,
    isDarkInnerApp: true,
    bgTop: Color(0xFF06080C),
    bgBottom: Color(0xFF131923),
    primaryInk: Color(0xFFFFFFFF),
    accentInk: Color(0xFF4ADE80),
    ribbonGlow: Color(0xFF34D399),
  ),
];

bool isBannersOnlyRequested() {
  final raw = Platform.environment['BANNERS_ONLY']?.trim().toLowerCase() ?? '';
  return raw == '1' || raw == 'true' || raw == 'yes';
}

Set<int>? resolveRequestedSlides() {
  final raw = Platform.environment['ONLY_SLIDES']?.trim() ?? '';
  if (raw.isEmpty) return null;
  final parsed = raw
      .split(',')
      .map((s) => int.tryParse(s.trim()))
      .whereType<int>()
      .where((i) => i >= 0 && i < 8)
      .toSet();
  return parsed.isEmpty ? null : parsed;
}

List<StoreLocaleSpec> resolveRequestedLocales() {
  final raw = Platform.environment['ONLY_LOCALE']?.trim() ?? '';
  if (raw.isEmpty) return kAllStoreLocaleSpecs;
  final wanted = raw
      .split(',')
      .map((s) => s.trim().toLowerCase())
      .where((s) => s.isNotEmpty)
      .toSet();
  final filtered = kAllStoreLocaleSpecs.where((spec) {
    return wanted.contains(spec.appCode.toLowerCase()) ||
        wanted.contains(spec.googlePlayDir.toLowerCase()) ||
        wanted.contains(spec.iosDir.toLowerCase());
  }).toList();
  return filtered.isNotEmpty ? filtered : kAllStoreLocaleSpecs;
}

Future<ByteData> _readFontFile(String path) async {
  final bytes = await File(path).readAsBytes();
  return ByteData.sublistView(bytes);
}

Future<void> _loadFontFamilyIfPresent(
  String familyName,
  List<String> filePaths,
) async {
  final existing = filePaths.where((f) => File(f).existsSync()).toList();
  if (existing.isEmpty) return;
  final loader = FontLoader(familyName);
  for (final file in existing) {
    loader.addFont(_readFontFile(file));
  }
  await loader.load();
}

bool _didLoadFonts = false;

Future<void> loadStudioTypographyAndIcons() async {
  if (_didLoadFonts) return;
  _didLoadFonts = true;

  sqfliteFfiInit();

  const sharedFonts = r'C:\SoraApps\_shared_fonts';
  const flutterFonts = r'C:\src\flutter\bin\cache\artifacts\material_fonts';
  const winFonts = r'C:\Windows\Fonts';

  await _loadFontFamilyIfPresent('MaterialIcons', <String>[
    '$flutterFonts\\materialicons-regular.otf',
  ]);
  await _loadFontFamilyIfPresent('PlusJakartaSans', <String>[
    'assets/fonts/PlusJakartaSans-Regular.ttf',
    'assets/fonts/PlusJakartaSans-Medium.ttf',
    'assets/fonts/PlusJakartaSans-SemiBold.ttf',
    'assets/fonts/PlusJakartaSans-Bold.ttf',
    '$sharedFonts\\PlusJakartaSans-ExtraBold.ttf',
  ]);
  await _loadFontFamilyIfPresent('IBMPlexSansArabic', <String>[
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
    'assets/fonts/IBMPlexSansArabic-Bold.ttf',
  ]);
  await _loadFontFamilyIfPresent('KanjiSealSerif', <String>[
    'assets/fonts/NotoSerifJP-Bold.ttf',
  ]);
  await _loadFontFamilyIfPresent('Inter', <String>[
    '$sharedFonts\\Inter-500.ttf',
    '$sharedFonts\\Inter-600.ttf',
    '$sharedFonts\\Inter-700.ttf',
    '$sharedFonts\\Inter-800.ttf',
    '$sharedFonts\\Inter-900.ttf',
  ]);
  for (final alias in <String>[
    'NotoSansJP',
    'Noto Sans JP',
    'Noto Sans CJK JP',
    'Hiragino Sans',
    'Yu Gothic UI',
  ]) {
    await _loadFontFamilyIfPresent(alias, <String>[
      '$sharedFonts\\NotoSansJP-Medium.otf',
      '$sharedFonts\\NotoSansJP-Bold.otf',
      '$sharedFonts\\NotoSansJP-Black.otf',
    ]);
  }
  for (final alias in <String>[
    'NotoSansKR',
    'Noto Sans KR',
    'Noto Sans CJK KR',
    'Apple SD Gothic Neo',
    'Malgun Gothic',
  ]) {
    await _loadFontFamilyIfPresent(alias, <String>[
      '$sharedFonts\\NotoSansKR-Medium.otf',
      '$sharedFonts\\NotoSansKR-Bold.otf',
      '$sharedFonts\\NotoSansKR-Black.otf',
    ]);
  }
  for (final alias in <String>[
    'MicrosoftJhengHei',
    'Microsoft JhengHei',
    'PingFang TC',
    'Heiti TC',
    'Noto Sans TC',
    'Noto Sans CJK TC',
  ]) {
    await _loadFontFamilyIfPresent(alias, <String>[
      '$sharedFonts\\MicrosoftJhengHei-Regular.ttf',
      '$sharedFonts\\MicrosoftJhengHei-Bold.ttf',
    ]);
  }
  await _loadFontFamilyIfPresent('SegoeUI', <String>[
    '$winFonts\\segoeui.ttf',
    '$winFonts\\segoeuib.ttf',
  ]);
  await _loadFontFamilyIfPresent('Segoe UI Emoji', <String>[
    '$winFonts\\seguiemj.ttf',
  ]);
  await _loadFontFamilyIfPresent('Roboto', <String>[
    '$flutterFonts\\roboto-regular.ttf',
    '$flutterFonts\\roboto-medium.ttf',
    '$flutterFonts\\roboto-bold.ttf',
    '$flutterFonts\\roboto-black.ttf',
  ]);
}

ThemeData buildStudioInnerTheme({
  required StoreLocaleSpec localeSpec,
  required bool isDark,
  required TargetPlatform platform,
}) {
  final base = isDark
      ? AppTheme.dark(localeSpec.locale)
      : AppTheme.light(localeSpec.locale);
  final primaryFont = localeSpec.uiFontFamily;
  final themedText = base.textTheme.apply(
    fontFamily: primaryFont,
    fontFamilyFallback: kStudioFontFallbacks,
  );
  final primaryThemedText = base.primaryTextTheme.apply(
    fontFamily: primaryFont,
    fontFamilyFallback: kStudioFontFallbacks,
  );
  final baseNav = base.navigationBarTheme;
  final patchedNav = baseNav.copyWith(
    labelTextStyle: WidgetStateProperty.resolveWith((states) {
      final resolved = baseNav.labelTextStyle?.resolve(states) ??
          themedText.labelMedium ??
          const TextStyle(fontSize: 12);
      return resolved.copyWith(
        fontFamily: primaryFont,
        fontFamilyFallback: kStudioFontFallbacks,
      );
    }),
  );
  return base.copyWith(
    platform: platform,
    textTheme: themedText,
    primaryTextTheme: primaryThemedText,
    navigationBarTheme: patchedNav,
    appBarTheme: base.appBarTheme.copyWith(
      titleTextStyle:
          (base.appBarTheme.titleTextStyle ?? themedText.titleLarge)?.copyWith(
            fontFamily: primaryFont,
            fontFamilyFallback: kStudioFontFallbacks,
          ),
    ),
    chipTheme: base.chipTheme.copyWith(
      labelStyle:
          (base.chipTheme.labelStyle ?? themedText.labelMedium)?.copyWith(
            fontFamily: primaryFont,
            fontFamilyFallback: kStudioFontFallbacks,
          ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Pure-Dart CRC32 + Opaque 24-Bit sRGB PNG Encoder (colorType = 2, Zero Alpha)
// ---------------------------------------------------------------------------

final List<int> _crcTable = (() {
  final table = List<int>.filled(256, 0);
  for (var n = 0; n < 256; n++) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      if ((c & 1) != 0) {
        c = 0xEDB88320 ^ (c >>> 1);
      } else {
        c = c >>> 1;
      }
    }
    table[n] = c;
  }
  return table;
})();

int _crc32(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final b in bytes) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >>> 8);
  }
  return (c ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}

void _writePngChunk(BytesBuilder out, String type, Uint8List data) {
  final typeBytes = ascii.encode(type);
  final lenData = ByteData(4)..setUint32(0, data.length, Endian.big);
  out.add(lenData.buffer.asUint8List());
  out.add(typeBytes);
  out.add(data);

  final crcInput = Uint8List(typeBytes.length + data.length)
    ..setRange(0, typeBytes.length, typeBytes)
    ..setRange(typeBytes.length, typeBytes.length + data.length, data);
  final crcData = ByteData(4)..setUint32(0, _crc32(crcInput), Endian.big);
  out.add(crcData.buffer.asUint8List());
}

Uint8List encodeOpaqueRgb24Png({
  required Uint8List rgbaBytes,
  required int width,
  required int height,
  int bgR = 15,
  int bgG = 17,
  int bgB = 21,
}) {
  final rgbStride = width * 3;
  final rawScanlines = Uint8List(height * (1 + rgbStride));
  var srcIdx = 0;
  var dstIdx = 0;
  for (var y = 0; y < height; y++) {
    rawScanlines[dstIdx++] = 0;
    for (var x = 0; x < width; x++) {
      final r = rgbaBytes[srcIdx];
      final g = rgbaBytes[srcIdx + 1];
      final b = rgbaBytes[srcIdx + 2];
      final a = rgbaBytes[srcIdx + 3];
      srcIdx += 4;
      if (a == 255) {
        rawScanlines[dstIdx] = r;
        rawScanlines[dstIdx + 1] = g;
        rawScanlines[dstIdx + 2] = b;
      } else {
        final inv = 255 - a;
        rawScanlines[dstIdx] = (r + ((bgR * inv + 127) ~/ 255)).clamp(0, 255);
        rawScanlines[dstIdx + 1] =
            (g + ((bgG * inv + 127) ~/ 255)).clamp(0, 255);
        rawScanlines[dstIdx + 2] =
            (b + ((bgB * inv + 127) ~/ 255)).clamp(0, 255);
      }
      dstIdx += 3;
    }
  }
  final compressed = Uint8List.fromList(
    ZLibCodec(level: 6).encode(rawScanlines),
  );
  final ihdr = ByteData(13)
    ..setUint32(0, width, Endian.big)
    ..setUint32(4, height, Endian.big)
    ..setUint8(8, 8) // 8-bit
    ..setUint8(9, 2) // colorType = 2 (Truecolor RGB24, ZERO alpha)
    ..setUint8(10, 0)
    ..setUint8(11, 0)
    ..setUint8(12, 0);

  final out = BytesBuilder(copy: false)
    ..add(const <int>[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  _writePngChunk(out, 'IHDR', ihdr.buffer.asUint8List());
  _writePngChunk(out, 'sRGB', Uint8List.fromList(const <int>[0]));
  _writePngChunk(out, 'IDAT', compressed);
  _writePngChunk(out, 'IEND', Uint8List(0));
  return out.toBytes();
}

Future<void> captureBoundaryToOpaquePng({
  required WidgetTester tester,
  required GlobalKey boundaryKey,
  required double pixelRatio,
  required int expectedWidth,
  required int expectedHeight,
  required String outputPath,
}) async {
  final boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final img = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    final rgba = byteData!.buffer.asUint8List();
    expect(img.width, expectedWidth);
    expect(img.height, expectedHeight);
    final pngBytes = encodeOpaqueRgb24Png(
      rgbaBytes: rgba,
      width: img.width,
      height: img.height,
    );
    img.dispose();

    final file = File(outputPath);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(pngBytes, flush: true);

    // Strictly verify IHDR header equals (expectedWidth, expectedHeight, 8, 2)
    final header = await file.openRead(0, 33).expand((b) => b).toList();
    final bd = ByteData.sublistView(Uint8List.fromList(header));
    expect(bd.getUint32(16, Endian.big), expectedWidth);
    expect(bd.getUint32(20, Endian.big), expectedHeight);
    expect(bd.getUint8(24), 8);
    expect(bd.getUint8(25), 2);
  });
}

// ---------------------------------------------------------------------------
// Realistic Synthetic Business Document Page PNG Generator
// ---------------------------------------------------------------------------

class ShowcaseDocumentAssets {
  ShowcaseDocumentAssets({
    required this.tempDir,
    required this.pagePngBytes,
    required this.pageImagePaths,
    required this.signaturePngBytes,
  });

  final Directory tempDir;
  final List<Uint8List> pagePngBytes;
  final List<String> pageImagePaths;
  final Uint8List signaturePngBytes;

  Future<void> dispose() async {
    if (tempDir.existsSync()) {
      try {
        await tempDir.delete(recursive: true);
      } catch (_) {}
    }
  }
}

Future<Uint8List> _renderSyntheticDocumentPagePng(int variant) async {
  const w = 420.0;
  const h = 594.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, w, h));

  // Crisp paper sheet
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, w, h),
    Paint()..color = const Color(0xFFFFFFFF),
  );

  final accent = switch (variant % 4) {
    0 => const Color(0xFFDC2626), // Executive Invoice Crimson
    1 => const Color(0xFF1E293B), // Legal Contract Slate
    2 => const Color(0xFF059669), // Financial Chart Emerald
    _ => const Color(0xFF4F46E5), // Technical Dossier Indigo
  };

  // Top editorial accent bar & header block
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(28, 28, 92, 12),
      const Radius.circular(4),
    ),
    Paint()..color = accent,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(28, 52, 238, 18),
      const Radius.circular(4),
    ),
    Paint()..color = const Color(0xFF0F172A),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(28, 78, 156, 9),
      const Radius.circular(3),
    ),
    Paint()..color = const Color(0xFF94A3B8),
  );

  // Right corner badge stamp box
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(316, 32, 76, 44),
      const Radius.circular(8),
    ),
    Paint()..color = accent.withValues(alpha: 0.12),
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(328, 48, 52, 11),
      const Radius.circular(3),
    ),
    Paint()..color = accent,
  );

  // Divider
  canvas.drawLine(
    const Offset(28, 106),
    const Offset(392, 106),
    Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1.5,
  );

  final bodyDark = Paint()..color = const Color(0xFF334155);
  final bodyMuted = Paint()..color = const Color(0xFFCBD5E1);
  final surfaceSoft = Paint()..color = const Color(0xFFF8FAFC);

  if (variant % 4 == 0) {
    // Invoice structured table
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 126, 364, 34),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFF1F5F9),
    );
    for (var row = 0; row < 6; row++) {
      final y = 176.0 + row * 40.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(36, y, 172 - (row % 3) * 24.0, 9),
          const Radius.circular(3),
        ),
        bodyDark,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(254, y, 44, 9),
          const Radius.circular(3),
        ),
        bodyMuted,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(328, y, 54, 9),
          const Radius.circular(3),
        ),
        bodyDark,
      );
      canvas.drawLine(
        Offset(28, y + 23),
        const Offset(392, 0).translate(0, y + 23),
        Paint()..color = const Color(0xFFF1F5F9),
      );
    }
    // Total summary card
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(218, 434, 174, 68),
        const Radius.circular(10),
      ),
      Paint()..color = accent.withValues(alpha: 0.10),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(234, 462, 140, 16),
        const Radius.circular(4),
      ),
      Paint()..color = accent,
    );
  } else if (variant % 4 == 2) {
    // Analytics report with bar chart
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 126, 364, 186),
        const Radius.circular(12),
      ),
      surfaceSoft,
    );
    final heights = <double>[68, 104, 86, 134, 118, 148];
    for (var b = 0; b < heights.length; b++) {
      final bx = 54.0 + b * 54.0;
      final bh = heights[b];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, 286 - bh, 30, bh),
          const Radius.circular(6),
        ),
        Paint()
          ..color = b == 5 ? accent : accent.withValues(alpha: 0.35 + b * 0.08),
      );
    }
    for (var line = 0; line < 7; line++) {
      final ly = 336.0 + line * 24.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(28, ly, line == 6 ? 210 : 356 - (line % 2) * 28.0, 9),
          const Radius.circular(3),
        ),
        line % 3 == 0 ? bodyDark : bodyMuted,
      );
    }
  } else {
    // Multi-clause Contract / Dossier paragraphs
    var y = 132.0;
    for (var section = 0; section < 3; section++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(28, y, 148, 12),
          const Radius.circular(3),
        ),
        Paint()..color = accent,
      );
      y += 24;
      for (var ln = 0; ln < 4; ln++) {
        final wLine = ln == 3 ? 228.0 : 360.0 - (ln % 2) * 18.0;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(28, y, wLine, 8.5),
            const Radius.circular(3),
          ),
          ln == 0 ? bodyDark : bodyMuted,
        );
        y += 19;
      }
      y += 18;
    }
    // Signature boxes at bottom
    canvas.drawLine(
      const Offset(28, 524),
      const Offset(182, 524),
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..strokeWidth = 1.4,
    );
    canvas.drawLine(
      const Offset(238, 524),
      const Offset(392, 524),
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..strokeWidth = 1.4,
    );
  }

  final picture = recorder.endRecording();
  final img = await picture.toImage(w.toInt(), h.toInt());
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  return bd!.buffer.asUint8List();
}

Future<Uint8List> _renderExecutiveSignaturePng() async {
  const w = 360.0;
  const h = 130.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, w, h));

  final pen = Paint()
    ..color = const Color(0xFF1E3A8A)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5.2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final path = Path()
    ..moveTo(24, 94)
    ..cubicTo(52, 22, 92, 18, 86, 86)
    ..cubicTo(82, 110, 126, 44, 152, 68)
    ..cubicTo(170, 88, 198, 36, 224, 72)
    ..cubicTo(246, 94, 286, 46, 332, 56);
  canvas.drawPath(path, pen);

  final flourish = Path()
    ..moveTo(46, 108)
    ..quadraticBezierTo(176, 88, 318, 96);
  canvas.drawPath(flourish, pen..strokeWidth = 2.8);

  final picture = recorder.endRecording();
  final img = await picture.toImage(w.toInt(), h.toInt());
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  return bd!.buffer.asUint8List();
}

Future<Uint8List> renderShowcaseHankoPng(LocaleSeedDocuments seedDocs) async {
  const s = 256.0;
  final spec = HankoSealSpec(
    style: HankoStyle.hizukein,
    maruinText: seedDocs.hankoSealKanji,
    hizukeinTopText: seedDocs.hankoTopBand,
    hizukeinBottomText: seedDocs.hankoBottomBand,
    hizukeinDate: DateTime(2026, 4, 16),
    calendarMode: seedDocs.hankoSealKanji == '佐藤'
        ? HankoDateCalendarMode.reiwa
        : HankoDateCalendarMode.gregorian,
  );
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, s, s));
  HankoSealPainter(spec: spec).paint(canvas, const Size(s, s));
  final picture = recorder.endRecording();
  final img = await picture.toImage(s.toInt(), s.toInt());
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  return bd!.buffer.asUint8List();
}

Future<ShowcaseDocumentAssets> buildGlobalShowcaseAssets() async {
  final dir = await Directory.systemTemp.createTemp('pdf_studio_shots_');
  final pngs = <Uint8List>[];
  final paths = <String>[];
  for (var i = 0; i < 4; i++) {
    final bytes = await _renderSyntheticDocumentPagePng(i);
    pngs.add(bytes);
    final f = File(p.join(dir.path, 'scan_page_0${i + 1}.png'));
    await f.writeAsBytes(bytes, flush: true);
    paths.add(f.path);
  }
  final sigBytes = await _renderExecutiveSignaturePng();
  return ShowcaseDocumentAssets(
    tempDir: dir,
    pagePngBytes: pngs,
    pageImagePaths: paths,
    signaturePngBytes: sigBytes,
  );
}

class ScreenshotNativePdfPlatform extends MockNativePdfPlatform {
  ScreenshotNativePdfPlatform({
    required Directory super.workingDirectory,
    required this.showcaseAssets,
  });

  final ShowcaseDocumentAssets showcaseAssets;

  @override
  Future<Uint8List> renderPageThumbnail({
    required String path,
    required int pageIndex,
    int widthPx = 320,
    String? password,
  }) async {
    final idx = pageIndex.abs() % showcaseAssets.pagePngBytes.length;
    return showcaseAssets.pagePngBytes[idx];
  }

  @override
  Future<CompressPdfResult> compressPdf(CompressPdfRequest request) async {
    final outFile = File(
      p.join(workingDirectory.path, 'compressed_showcase.pdf'),
    );
    await outFile.parent.create(recursive: true);
    if (!outFile.existsSync()) {
      final seeded = await seedSamplePdf(
        fileName: 'compressed_showcase.pdf',
        pageCount: 6,
      );
      return CompressPdfResult(
        outputPath: seeded.path,
        beforeBytes: 15518925, // 14.8 MB
        afterBytes: 1468006, // 1.4 MB -> Saved 90.5%! (< 2.0 MB Portal Ready)
        pageCount: 6,
      );
    }
    return CompressPdfResult(
      outputPath: outFile.path,
      beforeBytes: 15518925,
      afterBytes: 1468006,
      pageCount: 6,
    );
  }

  @override
  Future<PdfToImagesResult> pdfToImages(PdfToImagesRequest request) async {
    return PdfToImagesResult(imagePaths: showcaseAssets.pageImagePaths);
  }
}

class _InstantUnlockVaultAuthService extends VaultAuthService {
  @override
  Future<VaultAuthOutcome> authenticate({
    required String localizedReason,
  }) async {
    return VaultAuthOutcome.authenticated;
  }
}

// ---------------------------------------------------------------------------
// Monumental Capsule-Free Two-Tone Display Headline Widget
// ---------------------------------------------------------------------------

class StudioTwoToneDisplayHeadline extends StatelessWidget {
  const StudioTwoToneDisplayHeadline({
    super.key,
    required this.headline,
    required this.localeSpec,
    required this.primaryColor,
    required this.accentColor,
    required this.fontSizePt,
    required this.isDarkCanvas,
    this.textAlign = TextAlign.center,
    this.fitAlignment = Alignment.center,
    this.accentGradient,
  });

  final String headline;
  final StoreLocaleSpec localeSpec;
  final Color primaryColor;
  final Color accentColor;
  final double fontSizePt;
  final bool isDarkCanvas;
  final TextAlign textAlign;
  final AlignmentGeometry fitAlignment;
  final Gradient? accentGradient;

  @override
  Widget build(BuildContext context) {
    final isRtl = localeSpec.isRtl;
    final effectiveSize = fontSizePt * localeSpec.headlineScale;
    final letterSpacing = isRtl
        ? 0.0
        : effectiveSize * localeSpec.headlineLetterSpacingFactor;

    final rawLines = headline.split('\n');
    final line1 = rawLines.first.trim();
    final line2 = rawLines.length > 1
        ? rawLines.sublist(1).join(' ').trim()
        : '';

    final baseStyle = TextStyle(
      fontFamily: localeSpec.displayFontFamily,
      fontFamilyFallback: kStudioFontFallbacks,
      fontSize: effectiveSize,
      fontWeight: localeSpec.headlineWeight,
      letterSpacing: letterSpacing,
      height: localeSpec.headlineLineHeight,
      color: primaryColor,
      shadows: isDarkCanvas
          ? const <Shadow>[
              Shadow(
                color: Color(0x6E000000),
                blurRadius: 20,
                offset: Offset(0, 5),
              ),
            ]
          : const <Shadow>[],
      decoration: TextDecoration.none,
    );

    if (accentGradient != null && line2.isNotEmpty) {
      final crossAlign = textAlign == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start;
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: fitAlignment,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: crossAlign,
          children: <Widget>[
            Text(
              line1,
              textAlign: textAlign,
              style: baseStyle,
            ),
            Stack(
              children: <Widget>[
                if (isDarkCanvas)
                  Text(
                    line2,
                    textAlign: textAlign,
                    style: baseStyle.copyWith(color: Colors.transparent),
                  ),
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (Rect bounds) => accentGradient!.createShader(
                    Rect.fromLTWH(
                      0,
                      0,
                      math.max(1, bounds.width),
                      math.max(1, bounds.height),
                    ),
                  ),
                  child: Text(
                    line2,
                    textAlign: textAlign,
                    style: baseStyle.copyWith(
                      color: Colors.white,
                      shadows: const <Shadow>[],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: fitAlignment,
      child: Text.rich(
        TextSpan(
          children: <InlineSpan>[
            TextSpan(text: line1, style: baseStyle),
            if (line2.isNotEmpty)
              TextSpan(
                text: '\n$line2',
                style: baseStyle.copyWith(color: accentColor),
              ),
          ],
        ),
        textAlign: textAlign,
      ),
    );
  }
}

class StudioBannerCopyColumn extends StatelessWidget {
  const StudioBannerCopyColumn({
    super.key,
    required this.localeSpec,
    required this.columnWidth,
    required this.iconSize,
    required this.iconRadius,
    required this.brandFontSize,
    required this.headlineFontPt,
    required this.headlineBoxHeight,
    required this.sublineFontSize,
    required this.gapAfterBrand,
    required this.gapAfterHeadline,
  });

  final StoreLocaleSpec localeSpec;
  final double columnWidth;
  final double iconSize;
  final double iconRadius;
  final double brandFontSize;
  final double headlineFontPt;
  final double headlineBoxHeight;
  final double sublineFontSize;
  final double gapAfterBrand;
  final double gapAfterHeadline;

  @override
  Widget build(BuildContext context) {
    final subParts = localeSpec.featureSubline
        .split('•')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final subStyle = TextStyle(
      fontFamily: localeSpec.uiFontFamily,
      fontFamilyFallback: kStudioFontFallbacks,
      fontSize: sublineFontSize,
      height: 1.38,
      fontWeight: FontWeight.w600,
      color: const Color(0xFFE2E8F0),
      decoration: TextDecoration.none,
    );

    final dotStyle = subStyle.copyWith(
      color: const Color(0xFFFFC478),
      fontWeight: FontWeight.w800,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: iconSize,
              height: iconSize,
              padding: EdgeInsets.all(iconSize * 0.045),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(iconRadius + 2),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    Color(0xFFFFD89B),
                    Color(0xFFEF4444),
                    Color(0xFF7F1D1D),
                  ],
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.42),
                    blurRadius: iconSize * 0.42,
                    spreadRadius: 1,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: iconSize * 0.30,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(iconRadius),
                child: Image.asset(
                  'assets/images/app_logo.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: iconSize * 0.28),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    localeSpec.brandTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: localeSpec.displayFontFamily,
                      fontFamilyFallback: kStudioFontFallbacks,
                      fontSize: brandFontSize,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFFFF7ED),
                      decoration: TextDecoration.none,
                    ),
                  ),
                  SizedBox(height: iconSize * 0.11),
                  Container(
                    width: iconSize * 0.92,
                    height: math.max(2.5, iconSize * 0.055),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      gradient: const LinearGradient(
                        colors: <Color>[
                          Color(0xFFFFD485),
                          Color(0xFFEF4444),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: gapAfterBrand),
        SizedBox(
          width: columnWidth,
          height: headlineBoxHeight,
          child: StudioTwoToneDisplayHeadline(
            headline: localeSpec.featureHeadline,
            localeSpec: localeSpec,
            primaryColor: Colors.white,
            accentColor: const Color(0xFFFFB37B),
            accentGradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color(0xFFFFE29A),
                Color(0xFFFF9F68),
                Color(0xFFFF6B57),
              ],
              stops: <double>[0.0, 0.52, 1.0],
            ),
            fontSizePt: headlineFontPt,
            isDarkCanvas: true,
            textAlign: TextAlign.start,
            fitAlignment: AlignmentDirectional.centerStart,
          ),
        ),
        SizedBox(height: gapAfterHeadline),
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              for (var i = 0; i < subParts.length; i++) ...<InlineSpan>[
                if (i > 0) TextSpan(text: '  •  ', style: dotStyle),
                TextSpan(text: subParts[i], style: subStyle),
              ],
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Connected 8-Slide Panoramic PDF Studio Canvas Painter (With RTL Mirroring)
// ---------------------------------------------------------------------------

class PdfStudioPanoramicCanvasPainter extends CustomPainter {
  const PdfStudioPanoramicCanvasPainter({
    required this.slideIndex,
    required this.totalSlides,
    required this.theme,
    required this.isRtl,
  });

  final int slideIndex;
  final int totalSlides;
  final StudioSlideVisualTheme theme;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Base vertical brand studio gradient
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[theme.bgTop, theme.bgBottom],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // 2. Top-Shoulder Accent Rim Halo (3-point vertical color lock)
    final haloCenter = Offset(size.width * 0.5, size.height * 0.33);
    final haloRadius = size.width * 0.80;
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          theme.accentInk.withValues(alpha: theme.isDarkCanvas ? 0.24 : 0.13),
          theme.accentInk.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: haloCenter, radius: haloRadius));
    canvas.drawCircle(haloCenter, haloRadius, haloPaint);

    // 3. Subtle Swiss Precision Document Crop Brackets & Paper Arcs
    final guideColor =
        (theme.isDarkCanvas ? Colors.white : const Color(0xFF1E293B))
            .withValues(alpha: theme.isDarkCanvas ? 0.055 : 0.048);
    final guidePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = guideColor;
    for (final factor in <double>[0.36, 0.52, 0.68]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: haloCenter,
            width: size.width * factor * 1.45,
            height: size.width * factor * 1.85,
          ),
          const Radius.circular(24),
        ),
        guidePaint,
      );
    }

    // 4. Continuous Connected Panoramic Ribbon across all 8 slides (RTL-mirrored)
    canvas.save();
    if (isRtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1.0, 1.0);
    }
    canvas.translate(-size.width * slideIndex, 0);

    final totalW = size.width * totalSlides;
    final ribbonPath = Path();
    final tracePath = Path();
    const steps = 160;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = totalW * t;
      final waveY = size.height * 0.48 +
          math.sin(t * math.pi * 5.0 + 0.42) * (size.height * 0.10) +
          math.cos(t * math.pi * 2.5) * (size.height * 0.04);
      if (i == 0) {
        ribbonPath.moveTo(x, waveY);
        tracePath.moveTo(x, waveY - size.height * 0.025);
      } else {
        ribbonPath.lineTo(x, waveY);
        tracePath.lineTo(x, waveY - size.height * 0.025);
      }
    }

    canvas.drawPath(
      ribbonPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.15
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24)
        ..color = theme.ribbonGlow.withValues(
          alpha: theme.isDarkCanvas ? 0.22 : 0.13,
        ),
    );
    canvas.drawPath(
      ribbonPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = theme.ribbonGlow.withValues(
          alpha: theme.isDarkCanvas ? 0.44 : 0.28,
        ),
    );
    canvas.drawPath(
      tracePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = theme.accentInk.withValues(
          alpha: theme.isDarkCanvas ? 0.28 : 0.18,
        ),
    );

    // Seam connector nodes at x = size.width * k
    final nodeGlow = Paint()
      ..color = theme.ribbonGlow.withValues(
        alpha: theme.isDarkCanvas ? 0.36 : 0.22,
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    final nodeCore = Paint()
      ..color = theme.accentInk.withValues(
        alpha: theme.isDarkCanvas ? 0.75 : 0.48,
      );
    for (var k = 1; k < totalSlides; k++) {
      final seamT = k / totalSlides;
      final seamX = totalW * seamT;
      final seamY = size.height * 0.48 +
          math.sin(seamT * math.pi * 5.0 + 0.42) * (size.height * 0.10) +
          math.cos(seamT * math.pi * 2.5) * (size.height * 0.04);
      canvas.drawCircle(Offset(seamX, seamY), 16, nodeGlow);
      canvas.drawCircle(Offset(seamX, seamY), 4.5, nodeCore);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PdfStudioPanoramicCanvasPainter oldDelegate) =>
      oldDelegate.slideIndex != slideIndex || oldDelegate.isRtl != isRtl;
}

// ---------------------------------------------------------------------------
// Feature Graphic (1024x500) & Apple Header/Search Cultural Backdrop Painter
// (80% Crimson-Obsidian PDF Studio Brand DNA + 20% Regional Horizon Skyline)
// ---------------------------------------------------------------------------

class CulturalFeatureBackdropPainter extends CustomPainter {
  const CulturalFeatureBackdropPainter({
    required this.skyline,
    required this.isRtl,
  });

  final SkylineMotif skyline;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Rich Multi-Stop Velvet Obsidian-to-Garnet Architectural Studio Canvas
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: isRtl ? Alignment.topRight : Alignment.topLeft,
          end: isRtl ? Alignment.bottomLeft : Alignment.bottomRight,
          colors: const <Color>[
            Color(0xFF0B0408),
            Color(0xFF1B070E),
            Color(0xFF390B16),
            Color(0xFF56101E),
          ],
          stops: const <double>[0.0, 0.36, 0.72, 1.0],
        ).createShader(rect),
    );

    final deviceCenterX = isRtl ? size.width * 0.27 : size.width * 0.73;
    final leftPhoneX = deviceCenterX - size.width * 0.14;
    final rightPhoneX = deviceCenterX + size.width * 0.14;

    // 2. Diagonal Volumetric Keynote Light Beams Sweeping Across Device Stage
    final beamPath = Path();
    if (isRtl) {
      beamPath
        ..moveTo(0, 0)
        ..lineTo(size.width * 0.42, 0)
        ..lineTo(size.width * 0.56, size.height)
        ..lineTo(size.width * 0.08, size.height)
        ..close();
    } else {
      beamPath
        ..moveTo(size.width, 0)
        ..lineTo(size.width * 0.58, 0)
        ..lineTo(size.width * 0.44, size.height)
        ..lineTo(size.width * 0.92, size.height)
        ..close();
    }
    canvas.drawPath(
      beamPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            const Color(0xFFFFD494).withValues(alpha: 0.09),
            const Color(0xFFEF4444).withValues(alpha: 0.05),
            Colors.transparent,
          ],
        ).createShader(rect),
    );

    // 3. Tri-Color Volumetric Backlight Spotlights (3D Depth Separation for All 3 Phones!)
    // 3a. Left Wing Emerald Aura (< 2 MB Compressor)
    final leftAuraCenter = Offset(leftPhoneX, size.height * 0.56);
    final wingAuraRadius = size.height * 0.58;
    canvas.drawCircle(
      leftAuraCenter,
      wingAuraRadius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFF10B981).withValues(alpha: 0.24),
            const Color(0xFF34D399).withValues(alpha: 0.08),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.52, 1.0],
        ).createShader(
          Rect.fromCircle(center: leftAuraCenter, radius: wingAuraRadius),
        ),
    );

    // 3b. Right Wing Ice-Cyan / Silver Titanium Rim Aura (Carves Dark-Mode Vault Phone Out of Dark BG!)
    final rightAuraCenter = Offset(rightPhoneX, size.height * 0.54);
    final rightAuraRadius = size.height * 0.64;
    canvas.drawCircle(
      rightAuraCenter,
      rightAuraRadius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFF38BDF8).withValues(alpha: 0.34),
            const Color(0xFF818CF8).withValues(alpha: 0.13),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.54, 1.0],
        ).createShader(
          Rect.fromCircle(center: rightAuraCenter, radius: rightAuraRadius),
        ),
    );

    // 3c. Center Hero Solar-Vermilion & Warm Gold Core Spotlight
    final heroAuraOrigin = Offset(deviceCenterX, size.height * 0.48);
    final heroAuraRadius = size.height * 0.92;
    canvas.drawCircle(
      heroAuraOrigin,
      heroAuraRadius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFFEF4444).withValues(alpha: 0.44),
            const Color(0xFFFFB36B).withValues(alpha: 0.18),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.50, 1.0],
        ).createShader(
          Rect.fromCircle(center: heroAuraOrigin, radius: heroAuraRadius),
        ),
    );

    // 4. Precision PDF Radar Rings, Floating Glass Document Cards & Vermilion Seal Motif
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..color = const Color(0xFFFFD08A).withValues(alpha: 0.16);
    for (final r in <double>[0.30, 0.50, 0.72, 0.94]) {
      canvas.drawCircle(heroAuraOrigin, size.height * r, ringPaint);
    }

    // Floating translucent glass PDF sheet #1 (upper mid-stage)
    _paintFloatingGlassPdfCard(
      canvas: canvas,
      center: Offset(
        isRtl ? size.width * 0.46 : size.width * 0.54,
        size.height * 0.20,
      ),
      width: size.height * 0.17,
      height: size.height * 0.23,
      angle: isRtl ? 0.24 : -0.24,
      accent: const Color(0xFFFFB870),
    );

    // Floating translucent Vermilion Hanko seal ring watermark (upper outer corner)
    final sealCenter = Offset(
      isRtl ? size.width * 0.09 : size.width * 0.91,
      size.height * 0.19,
    );
    final sealR = size.height * 0.115;
    final sealPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.008
      ..color = const Color(0xFFFF6B57).withValues(alpha: 0.20);
    canvas.drawCircle(sealCenter, sealR, sealPaint);
    canvas.drawCircle(
      sealCenter,
      sealR * 0.84,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xFFFFB870).withValues(alpha: 0.16),
    );
    canvas.drawLine(
      Offset(sealCenter.dx - sealR * 0.78, sealCenter.dy - sealR * 0.28),
      Offset(sealCenter.dx + sealR * 0.78, sealCenter.dy - sealR * 0.28),
      sealPaint..strokeWidth = size.height * 0.004,
    );
    canvas.drawLine(
      Offset(sealCenter.dx - sealR * 0.78, sealCenter.dy + sealR * 0.28),
      Offset(sealCenter.dx + sealR * 0.78, sealCenter.dy + sealR * 0.28),
      sealPaint,
    );

    // 5. Warm Horizon Rim Glow + 20% Regional Cultural Skyline Silhouette
    final horizonRect = Rect.fromLTWH(0, size.height * 0.70, size.width, size.height * 0.30);
    canvas.drawRect(
      horizonRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: <Color>[
            const Color(0xFFFF8A5B).withValues(alpha: 0.20),
            Colors.transparent,
          ],
        ).createShader(horizonRect),
    );
    _paintCulturalSkyline(canvas, size, deviceCenterX);

    // 6. Directional Copy-Column Contrast Vignette (Strictly Protects Text Side Only, Never Dims Right Wing!)
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: isRtl ? Alignment.centerRight : Alignment.centerLeft,
          end: isRtl ? Alignment.centerLeft : Alignment.centerRight,
          colors: <Color>[
            const Color(0xFF0A0306).withValues(alpha: 0.92),
            const Color(0xFF16050B).withValues(alpha: 0.72),
            Colors.transparent,
          ],
          stops: const <double>[0.0, 0.38, 0.56],
        ).createShader(rect),
    );
  }

  void _paintFloatingGlassPdfCard({
    required Canvas canvas,
    required Offset center,
    required double width,
    required double height,
    required double angle,
    required Color accent,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final cardRect = Rect.fromCenter(
      center: Offset.zero,
      width: width,
      height: height,
    );
    final rrect = RRect.fromRectAndRadius(
      cardRect,
      Radius.circular(height * 0.10),
    );
    canvas.drawRRect(
      rrect,
      Paint()..color = Colors.white.withValues(alpha: 0.045),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = accent.withValues(alpha: 0.24),
    );
    final barPaint = Paint()
      ..strokeWidth = height * 0.045
      ..strokeCap = StrokeCap.round
      ..color = accent.withValues(alpha: 0.22);
    for (var i = 0; i < 4; i++) {
      final y = cardRect.top + height * (0.26 + i * 0.16);
      final wFactor = i == 0 ? 0.45 : (i == 3 ? 0.55 : 0.72);
      canvas.drawLine(
        Offset(cardRect.left + width * 0.15, y),
        Offset(cardRect.left + width * (0.15 + wFactor), y),
        barPaint,
      );
    }
    canvas.restore();
  }

  void _paintCulturalSkyline(Canvas canvas, Size size, double centerX) {
    final baseY = size.height;
    final unit = size.height * 0.0115;
    final silPaint = Paint()
      ..color = const Color(0xFFFFC078).withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;
    final rimStrokePaint = Paint()
      ..color = const Color(0xFFFFD89E).withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;
    final path = Path()..moveTo(centerX - size.width * 0.34, baseY);

    switch (skyline) {
      case SkylineMotif.tokyoFuji:
        path.lineTo(centerX - 62 * unit, baseY);
        path.quadraticBezierTo(
          centerX - 24 * unit,
          baseY - 26 * unit,
          centerX - 14 * unit,
          baseY - 26 * unit,
        );
        path.lineTo(centerX - 6 * unit, baseY - 26 * unit);
        path.quadraticBezierTo(
          centerX + 4 * unit,
          baseY - 26 * unit,
          centerX + 36 * unit,
          baseY,
        );
        final sx = centerX + 34 * unit;
        path.moveTo(sx - 5 * unit, baseY);
        path.lineTo(sx - 1 * unit, baseY - 36 * unit);
        path.lineTo(sx + 1 * unit, baseY - 36 * unit);
        path.lineTo(sx + 5 * unit, baseY);
      case SkylineMotif.riyadhGulf:
        path.lineTo(centerX - 36 * unit, baseY);
        path.lineTo(centerX - 20 * unit, baseY - 21 * unit);
        path.lineTo(centerX - 4 * unit, baseY);
        path.lineTo(centerX + 24 * unit, baseY);
        path.lineTo(centerX + 26 * unit, baseY - 38 * unit);
        path.lineTo(centerX + 31 * unit, baseY - 30 * unit);
        path.lineTo(centerX + 36 * unit, baseY - 38 * unit);
        path.lineTo(centerX + 38 * unit, baseY);
      case SkylineMotif.parisEiffel:
        final ex = centerX - 18 * unit;
        path.moveTo(ex - 11 * unit, baseY);
        path.quadraticBezierTo(
          ex - 3 * unit,
          baseY - 18 * unit,
          ex - 1.2 * unit,
          baseY - 38 * unit,
        );
        path.lineTo(ex + 1.2 * unit, baseY - 38 * unit);
        path.quadraticBezierTo(
          ex + 3 * unit,
          baseY - 18 * unit,
          ex + 11 * unit,
          baseY,
        );
      case SkylineMotif.seoulTower:
        path.lineTo(centerX - 40 * unit, baseY);
        path.quadraticBezierTo(
          centerX - 10 * unit,
          baseY - 16 * unit,
          centerX + 24 * unit,
          baseY,
        );
        final tx = centerX - 8 * unit;
        path.moveTo(tx - 1.6 * unit, baseY - 13 * unit);
        path.lineTo(tx - 1.2 * unit, baseY - 38 * unit);
        path.lineTo(tx + 1.2 * unit, baseY - 38 * unit);
        path.lineTo(tx + 1.6 * unit, baseY - 13 * unit);
      case SkylineMotif.berlinTower:
        final bx = centerX + 22 * unit;
        path.moveTo(bx - 2 * unit, baseY);
        path.lineTo(bx - 0.9 * unit, baseY - 38 * unit);
        path.lineTo(bx + 0.9 * unit, baseY - 38 * unit);
        path.lineTo(bx + 2 * unit, baseY);
        canvas.drawCircle(Offset(bx, baseY - 28 * unit), 3.8 * unit, silPaint);
      case SkylineMotif.taipei101:
        final tx = centerX - 14 * unit;
        path.moveTo(tx - 6 * unit, baseY);
        for (var seg = 0; seg < 5; seg++) {
          final y0 = baseY - seg * 6 * unit;
          final y1 = y0 - 6 * unit;
          path.lineTo(tx - 5 * unit, y0);
          path.lineTo(tx - 6.5 * unit, y1);
        }
        path.lineTo(tx, baseY - 39 * unit);
        for (var seg = 4; seg >= 0; seg--) {
          final y1 = baseY - (seg + 1) * 6 * unit;
          final y0 = y1 + 6 * unit;
          path.lineTo(tx + 6.5 * unit, y1);
          path.lineTo(tx + 5 * unit, y0);
        }
        path.lineTo(tx + 6 * unit, baseY);
      case SkylineMotif.romeColosseum:
        final rx = centerX - 24 * unit;
        path.addRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(rx, baseY - 22 * unit, 48 * unit, 22 * unit),
            topLeft: Radius.circular(6 * unit),
            topRight: Radius.circular(14 * unit),
          ),
        );
      case SkylineMotif.amsterdamGables:
        for (var g = -2; g <= 2; g++) {
          final gx = centerX + g * 13 * unit;
          path.moveTo(gx - 5.5 * unit, baseY);
          path.lineTo(gx - 5.5 * unit, baseY - 20 * unit);
          path.lineTo(gx, baseY - 28 * unit);
          path.lineTo(gx + 5.5 * unit, baseY - 20 * unit);
          path.lineTo(gx + 5.5 * unit, baseY);
        }
      case SkylineMotif.istanbulGalata:
        final ix = centerX - 10 * unit;
        path.moveTo(ix - 5 * unit, baseY);
        path.lineTo(ix - 5 * unit, baseY - 26 * unit);
        path.lineTo(ix, baseY - 36 * unit);
        path.lineTo(ix + 5 * unit, baseY - 26 * unit);
        path.lineTo(ix + 5 * unit, baseY);
      default:
        final offsets = <List<double>>[
          [-42, 15],
          [-34, 24],
          [-26, 17],
          [-18, 34],
          [-10, 21],
          [-2, 29],
          [8, 18],
          [18, 37],
          [28, 23],
          [38, 16],
        ];
        var cursorX = centerX - 48 * unit;
        path.moveTo(cursorX, baseY);
        for (final pair in offsets) {
          final bx = centerX + pair[0] * unit;
          final bh = pair[1] * unit;
          path.lineTo(bx, baseY);
          path.lineTo(bx, baseY - bh);
          path.lineTo(bx + 6.5 * unit, baseY - bh);
          path.lineTo(bx + 6.5 * unit, baseY);
          cursorX = bx + 6.5 * unit;
        }
        path.lineTo(cursorX + 8 * unit, baseY);
    }

    path.close();
    canvas.drawPath(path, silPaint);
    canvas.drawPath(path, rimStrokePaint);
  }

  @override
  bool shouldRepaint(covariant CulturalFeatureBackdropPainter oldDelegate) =>
      oldDelegate.skyline != skyline || oldDelegate.isRtl != isRtl;
}

// ---------------------------------------------------------------------------
// Platform-Authentic Hardware Mockups & System Chrome Overlays
// ---------------------------------------------------------------------------

class AndroidSystemChromeFrame extends StatelessWidget {
  const AndroidSystemChromeFrame({
    super.key,
    required this.isDarkUi,
    required this.backgroundColor,
    required this.child,
  });

  final bool isDarkUi;
  final Color backgroundColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fg = isDarkUi ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: backgroundColor,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            child,
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 34,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          '09:41',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kStudioFontFallbacks,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: fg,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(Icons.wifi_rounded, size: 15, color: fg),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.signal_cellular_4_bar_rounded,
                              size: 14,
                              color: fg,
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.battery_full_rounded,
                              size: 15,
                              color: fg,
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      width: 13.5,
                      height: 13.5,
                      decoration: BoxDecoration(
                        color: const Color(0xFF050709),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF1F2933),
                          width: 1.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 7,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 108,
                  height: 4,
                  decoration: BoxDecoration(
                    color: fg.withValues(alpha: 0.34),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AndroidFlagshipDeviceMockup extends StatelessWidget {
  const AndroidFlagshipDeviceMockup({
    super.key,
    required this.outerWidth,
    required this.outerHeight,
    required this.bezel,
    required this.outerRadius,
    required this.innerRadius,
    required this.ambientGlowColor,
    required this.screenChild,
  });

  final double outerWidth;
  final double outerHeight;
  final double bezel;
  final double outerRadius;
  final double innerRadius;
  final Color ambientGlowColor;
  final Widget screenChild;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: outerWidth + 8,
        height: outerHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned(
              right: 0,
              top: outerHeight * 0.20,
              child: Container(
                width: 3.2,
                height: outerHeight * 0.11,
                decoration: BoxDecoration(
                  color: const Color(0xFF394652),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: outerHeight * 0.34,
              child: Container(
                width: 3.2,
                height: outerHeight * 0.055,
                decoration: BoxDecoration(
                  color: const Color(0xFF475765),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            Positioned(
              left: 4,
              top: 0,
              width: outerWidth,
              height: outerHeight,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(outerRadius),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      Color(0xFF4B5966),
                      Color(0xFF1F2730),
                      Color(0xFF12171D),
                      Color(0xFF333F4B),
                    ],
                    stops: <double>[0.0, 0.30, 0.72, 1.0],
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: ambientGlowColor.withValues(alpha: 0.20),
                      blurRadius: 36,
                      spreadRadius: 2,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.38),
                      blurRadius: 34,
                      offset: const Offset(0, 18),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.20),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(bezel),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF070A0D),
                    borderRadius: BorderRadius.circular(innerRadius + 1.5),
                  ),
                  padding: const EdgeInsets.all(1.5),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(innerRadius),
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        screenChild,
                        IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.centerRight,
                                colors: <Color>[
                                  Colors.white.withValues(alpha: 0.045),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum AppleFormFactor {
  iphone63DynamicIsland,
  ipad13,
  iphoneFoldInner76,
}

class IosSystemChromeFrame extends StatelessWidget {
  const IosSystemChromeFrame({
    super.key,
    required this.formFactor,
    required this.isDarkUi,
    required this.backgroundColor,
    required this.child,
  });

  final AppleFormFactor formFactor;
  final bool isDarkUi;
  final Color backgroundColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fg = isDarkUi ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
    final isIphone = formFactor == AppleFormFactor.iphone63DynamicIsland;
    final homeBarWidth = switch (formFactor) {
      AppleFormFactor.iphone63DynamicIsland => 136.0,
      AppleFormFactor.ipad13 => 272.0,
      AppleFormFactor.iphoneFoldInner76 => 184.0,
    };

    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: backgroundColor,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            child,
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: isIphone ? 54 : 26,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isIphone ? 26 : 22),
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          isIphone ? '9:41' : '9:41  Thu Apr 16',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kStudioFontFallbacks,
                            fontSize: isIphone ? 15 : 12.5,
                            fontWeight: FontWeight.w700,
                            color: fg,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.signal_cellular_alt_rounded,
                              size: 16,
                              color: fg,
                            ),
                            const SizedBox(width: 5),
                            Icon(Icons.wifi_rounded, size: 16, color: fg),
                            const SizedBox(width: 5),
                            Icon(
                              Icons.battery_full_rounded,
                              size: 17,
                              color: fg,
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (isIphone)
                      Positioned(
                        top: 11,
                        child: Container(
                          width: 124,
                          height: 35,
                          decoration: BoxDecoration(
                            color: const Color(0xFF040608),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 13),
                          child: Container(
                            width: 11,
                            height: 11,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF101B29),
                              border: Border.all(
                                color: const Color(0xFF1E3046),
                                width: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (formFactor == AppleFormFactor.iphoneFoldInner76)
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 3.2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            Colors.black.withValues(alpha: 0.03),
                            Colors.white.withValues(alpha: 0.055),
                            Colors.black.withValues(alpha: 0.025),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              bottom: 7,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: homeBarWidth,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: fg.withValues(alpha: 0.36),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppleTitaniumDeviceMockup extends StatelessWidget {
  const AppleTitaniumDeviceMockup({
    super.key,
    required this.formFactor,
    required this.outerWidth,
    required this.outerHeight,
    required this.bezel,
    required this.outerRadius,
    required this.innerRadius,
    required this.ambientGlowColor,
    required this.screenChild,
  });

  final AppleFormFactor formFactor;
  final double outerWidth;
  final double outerHeight;
  final double bezel;
  final double outerRadius;
  final double innerRadius;
  final Color ambientGlowColor;
  final Widget screenChild;

  @override
  Widget build(BuildContext context) {
    final isIphone = formFactor == AppleFormFactor.iphone63DynamicIsland;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: outerWidth + 10,
        height: outerHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            if (isIphone) ...<Widget>[
              Positioned(
                left: 1,
                top: outerHeight * 0.16,
                child: Container(
                  width: 3.2,
                  height: outerHeight * 0.036,
                  decoration: BoxDecoration(
                    color: const Color(0xFF475461),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              Positioned(
                left: 1,
                top: outerHeight * 0.22,
                child: Container(
                  width: 3.2,
                  height: outerHeight * 0.065,
                  decoration: BoxDecoration(
                    color: const Color(0xFF475461),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              Positioned(
                left: 1,
                top: outerHeight * 0.30,
                child: Container(
                  width: 3.2,
                  height: outerHeight * 0.065,
                  decoration: BoxDecoration(
                    color: const Color(0xFF475461),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
            Positioned(
              right: 1,
              top: outerHeight * (isIphone ? 0.24 : 0.12),
              child: Container(
                width: 3.2,
                height: outerHeight * (isIphone ? 0.095 : 0.055),
                decoration: BoxDecoration(
                  color: const Color(0xFF475461),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            Positioned(
              left: 5,
              top: 0,
              width: outerWidth,
              height: outerHeight,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(outerRadius),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      Color(0xFF566370),
                      Color(0xFF232B34),
                      Color(0xFF12161B),
                      Color(0xFF3A4652),
                    ],
                    stops: <double>[0.0, 0.28, 0.74, 1.0],
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: ambientGlowColor.withValues(alpha: 0.20),
                      blurRadius: 38,
                      spreadRadius: 2,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.40),
                      blurRadius: 36,
                      offset: const Offset(0, 18),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(bezel),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(innerRadius),
                      child: Stack(
                        fit: StackFit.expand,
                        children: <Widget>[
                          screenChild,
                          IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.centerRight,
                                  colors: <Color>[
                                    Colors.white.withValues(alpha: 0.045),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isIphone)
                      Align(
                        alignment:
                            formFactor == AppleFormFactor.iphoneFoldInner76
                                ? const Alignment(0.55, -1.0)
                                : Alignment.topCenter,
                        child: Transform.translate(
                          offset: Offset(0, -bezel * 0.52),
                          child: Container(
                            width: 5.5,
                            height: 5.5,
                            decoration: const BoxDecoration(
                              color: Color(0xFF0C1520),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3-Screen Flagship Trio Fan Showcase (Feature Graphic + Header + Search Card)
// ---------------------------------------------------------------------------

class StudioThreePhoneTrioStage extends StatelessWidget {
  const StudioThreePhoneTrioStage({
    super.key,
    required this.isIos,
    required this.stageWidth,
    required this.stageHeight,
    required this.centerPhoneWidth,
    required this.centerPhoneTop,
    required this.wingPhoneWidth,
    required this.wingPhoneTop,
    required this.centerScreenImage,
    required this.leftWingScreenImage,
    required this.rightWingScreenImage,
    this.wingTiltRadians = 0.096, // ~5.5 degrees outward fan
  });

  final bool isIos;
  final double stageWidth;
  final double stageHeight;
  final double centerPhoneWidth;
  final double centerPhoneTop;
  final double wingPhoneWidth;
  final double wingPhoneTop;
  final ui.Image? centerScreenImage;
  final ui.Image? leftWingScreenImage;
  final ui.Image? rightWingScreenImage;
  final double wingTiltRadians;

  Widget _buildScreenImage(ui.Image? image, Color fallbackBg) {
    return ColoredBox(
      color: fallbackBg,
      child: image != null
          ? FittedBox(
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: image.width.toDouble(),
                height: image.height.toDouble(),
                child: RawImage(image: image),
              ),
            )
          : const SizedBox.expand(),
    );
  }

  Widget _buildDevice({
    required double outerWidth,
    required Color glowColor,
    required Color rimHighlightColor,
    required double rimHighlightAlpha,
    required Color screenBg,
    required ui.Image? image,
    bool isHeroCenter = false,
  }) {
    final outerHeight = outerWidth * (isIos ? 2.124 : 2.121);
    final bezel = outerWidth * 0.022;
    final outerRadius = outerWidth * 0.114;
    final innerRadius = outerWidth * 0.093;
    final screen = _buildScreenImage(image, screenBg);
    final sidePad = isIos ? 5.0 : 4.0;

    final Widget mockup = isIos
        ? AppleTitaniumDeviceMockup(
            formFactor: AppleFormFactor.iphone63DynamicIsland,
            outerWidth: outerWidth,
            outerHeight: outerHeight,
            bezel: bezel,
            outerRadius: outerRadius,
            innerRadius: innerRadius,
            ambientGlowColor: glowColor,
            screenChild: screen,
          )
        : AndroidFlagshipDeviceMockup(
            outerWidth: outerWidth,
            outerHeight: outerHeight,
            bezel: bezel,
            outerRadius: outerRadius,
            innerRadius: innerRadius,
            ambientGlowColor: glowColor,
            screenChild: screen,
          );

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        // Volumetric 3D Rim-Light Backlight Halo + Deep Elevation Contact Shadow
        Positioned(
          left: sidePad,
          top: 0,
          width: outerWidth,
          height: outerHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(outerRadius),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: glowColor.withValues(alpha: isHeroCenter ? 0.36 : 0.32),
                  blurRadius: isHeroCenter ? 46 : 36,
                  spreadRadius: isHeroCenter ? 4 : 2,
                  offset: const Offset(0, 6),
                ),
                if (isHeroCenter)
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.62),
                    blurRadius: 44,
                    spreadRadius: 5,
                    offset: const Offset(0, 18),
                  ),
              ],
            ),
          ),
        ),
        mockup,
        // Specular Outer Titanium Rim Catchlight (Makes Dark-Mode Wing Pop Off Dark Canvas!)
        Positioned(
          left: sidePad,
          top: 0,
          width: outerWidth,
          height: outerHeight,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(outerRadius),
                border: Border.all(
                  color: rimHighlightColor.withValues(alpha: rimHighlightAlpha),
                  width: isHeroCenter ? 1.5 : 1.35,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final sideExtra = isIos ? 10.0 : 8.0;
    final wingBoxWidth = wingPhoneWidth + sideExtra;
    final wingHeight = wingPhoneWidth * (isIos ? 2.124 : 2.121);
    final centerBoxWidth = centerPhoneWidth + sideExtra;
    final centerHeight = centerPhoneWidth * (isIos ? 2.124 : 2.121);
    final tiltPad = (math.sin(wingTiltRadians) * wingHeight * 0.32)
        .ceilToDouble();

    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: stageWidth,
        height: stageHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            // 1. Left Wing Phone (< 2 MB Smart Compressor — Emerald Rim Glow)
            Positioned(
              left: tiltPad,
              top: wingPhoneTop,
              width: wingBoxWidth,
              height: wingHeight,
              child: Transform.rotate(
                angle: -wingTiltRadians,
                alignment: Alignment.center,
                child: _buildDevice(
                  outerWidth: wingPhoneWidth,
                  glowColor: const Color(0xFF10B981),
                  rimHighlightColor: const Color(0xFF6EE7B7),
                  rimHighlightAlpha: 0.38,
                  screenBg: const Color(0xFFF8F9FB),
                  image: leftWingScreenImage,
                ),
              ),
            ),
            // 2. Right Wing Phone (Dark Mode Biometric Private Vault — Crisp Cyan/Silver Rim Separation!)
            Positioned(
              right: tiltPad,
              top: wingPhoneTop,
              width: wingBoxWidth,
              height: wingHeight,
              child: Transform.rotate(
                angle: wingTiltRadians,
                alignment: Alignment.center,
                child: _buildDevice(
                  outerWidth: wingPhoneWidth,
                  glowColor: const Color(0xFF38BDF8),
                  rimHighlightColor: const Color(0xFFBAE6FD),
                  rimHighlightAlpha: 0.52,
                  screenBg: const Color(0xFF0F1115),
                  image: rightWingScreenImage,
                ),
              ),
            ),
            // 3. Center Front Hero Phone (Bento PDF Studio Hub — Solar Coral-Gold Hero Rim)
            Positioned(
              left: (stageWidth - centerBoxWidth) / 2,
              top: centerPhoneTop,
              width: centerBoxWidth,
              height: centerHeight,
              child: _buildDevice(
                outerWidth: centerPhoneWidth,
                glowColor: const Color(0xFFFF7A59),
                rimHighlightColor: const Color(0xFFFFD8A8),
                rimHighlightAlpha: 0.48,
                screenBg: const Color(0xFFF8F9FB),
                image: centerScreenImage,
                isHeroCenter: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Android Slide 07: Stylized Android Home Screen with Live 4x2 & 2x2 Widgets
// (Zero Third-Party Trademarks, Localized Labels)
// ---------------------------------------------------------------------------

class StylizedAndroidHomeWidgetsShowcase extends StatelessWidget {
  const StylizedAndroidHomeWidgetsShowcase({
    super.key,
    required this.localeSpec,
    required this.topSafePadding,
    required this.bottomSafePadding,
  });

  final StoreLocaleSpec localeSpec;
  final double topSafePadding;
  final double bottomSafePadding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF1A070B),
            Color(0xFF2B0D14),
            Color(0xFF151924),
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: -36,
            right: -30,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    const Color(0xFFDC2626).withValues(alpha: 0.30),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              18,
              topSafePadding + 14,
              18,
              bottomSafePadding + 14,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Android At-a-Glance Date Header
                Text(
                  localeSpec.atAGlanceDate,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: localeSpec.displayFontFamily,
                    fontFamilyFallback: kStudioFontFallbacks,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    decoration: TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 16),

                // 1. Live 4x2 Full PDF Offline Studio Widget
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF181B22),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFF2E3545),
                      width: 1.4,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _WidgetActionTile(
                              icon: Icons.document_scanner_outlined,
                              label: l10n.toolCameraScanTitle,
                              bg: const Color(0xFFDC2626),
                              fg: Colors.white,
                              iconColor: Colors.white,
                              localeSpec: localeSpec,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _WidgetActionTile(
                              icon: Icons.photo_library_outlined,
                              label: l10n.toolPhotoToPdfTitle,
                              bg: const Color(0xFF222733),
                              fg: const Color(0xFFF1F5F9),
                              iconColor: const Color(0xFF818CF8),
                              localeSpec: localeSpec,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _WidgetActionTile(
                              icon: Icons.compress_rounded,
                              label: l10n.toolCompressPdfTitle,
                              bg: const Color(0xFF222733),
                              fg: const Color(0xFFF1F5F9),
                              iconColor: const Color(0xFF34D399),
                              localeSpec: localeSpec,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF222733),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF2E3545)),
                        ),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.picture_as_pdf_rounded,
                              size: 18,
                              color: Color(0xFFF87171),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                localeSpec.isRtl
                                    ? 'فاتورة_ضريبية_معتمدة.pdf'
                                    : '${localeSpec.seedDocs.docInvoice}.pdf',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: localeSpec.uiFontFamily,
                                  fontFamilyFallback: kStudioFontFallbacks,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFF1F5F9),
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF064E3B),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '1.2 MB',
                                textDirection: TextDirection.ltr,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF34D399),
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Live 2x2 Compact Quick Scan Widget + Circular Android Icons
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.28),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 13,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDC2626),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: <Widget>[
                                  const Icon(
                                    Icons.document_scanner_outlined,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      l10n.toolCameraScanTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: localeSpec.uiFontFamily,
                                        fontFamilyFallback:
                                            kStudioFontFallbacks,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 13,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Row(
                                children: <Widget>[
                                  const Icon(
                                    Icons.photo_library_outlined,
                                    color: Color(0xFF4F46E5),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      l10n.toolPhotoToPdfTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: localeSpec.uiFontFamily,
                                        fontFamilyFallback:
                                            kStudioFontFallbacks,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1E293B),
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Column(
                          children: <Widget>[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: <Widget>[
                                _CircularLauncherIcon(
                                  isAppLogo: true,
                                  label: l10n.appTitle,
                                  localeSpec: localeSpec,
                                ),
                                _CircularLauncherIcon(
                                  icon: Icons.folder_copy_outlined,
                                  label: l10n.navLibrary,
                                  localeSpec: localeSpec,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: <Widget>[
                                _CircularLauncherIcon(
                                  icon: Icons.shield_outlined,
                                  label: l10n.navVault,
                                  localeSpec: localeSpec,
                                ),
                                _CircularLauncherIcon(
                                  icon: Icons.tune_rounded,
                                  label: l10n.navSettings,
                                  localeSpec: localeSpec,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),

                // Bottom Android Frosted Dock
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: <Widget>[
                      _DockCircleIcon(isAppLogo: true),
                      _DockCircleIcon(icon: Icons.document_scanner_outlined),
                      _DockCircleIcon(icon: Icons.compress_rounded),
                      _DockCircleIcon(icon: Icons.draw_outlined),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WidgetActionTile extends StatelessWidget {
  const _WidgetActionTile({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.iconColor,
    required this.localeSpec,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final Color iconColor;
  final StoreLocaleSpec localeSpec;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 21, color: iconColor),
          const SizedBox(height: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: localeSpec.uiFontFamily,
              fontFamilyFallback: kStudioFontFallbacks,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: fg,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircularLauncherIcon extends StatelessWidget {
  const _CircularLauncherIcon({
    required this.label,
    required this.localeSpec,
    this.icon,
    this.isAppLogo = false,
  });

  final String label;
  final StoreLocaleSpec localeSpec;
  final IconData? icon;
  final bool isAppLogo;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isAppLogo
                ? Colors.white
                : Colors.white.withValues(alpha: 0.14),
            border: isAppLogo
                ? null
                : Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          clipBehavior: Clip.antiAlias,
          child: isAppLogo
              ? Image.asset('assets/images/app_logo.png', fit: BoxFit.cover)
              : Icon(icon, color: Colors.white, size: 23),
        ),
        const SizedBox(height: 5),
        SizedBox(
          width: 66,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: localeSpec.uiFontFamily,
              fontFamilyFallback: kStudioFontFallbacks,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ],
    );
  }
}

class _DockCircleIcon extends StatelessWidget {
  const _DockCircleIcon({this.icon, this.isAppLogo = false});

  final IconData? icon;
  final bool isAppLogo;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isAppLogo ? Colors.white : Colors.white.withValues(alpha: 0.16),
      ),
      clipBehavior: Clip.antiAlias,
      child: isAppLogo
          ? Image.asset('assets/images/app_logo.png', fit: BoxFit.cover)
          : Icon(icon, color: Colors.white, size: 22),
    );
  }
}

// ---------------------------------------------------------------------------
// Live Slide Container & Real Mounted Screen Harness
// ---------------------------------------------------------------------------

class PreparedSlideHarness {
  PreparedSlideHarness({
    required this.container,
    required this.nativePdf,
    required this.managedDir,
    required this.invoiceDoc,
    required this.contractDoc,
    required this.resumeDoc,
    required this.hankoPngBytes,
  });

  final ProviderContainer container;
  final ScreenshotNativePdfPlatform nativePdf;
  final Directory managedDir;
  final PdfDocumentRecord invoiceDoc;
  final PdfDocumentRecord contractDoc;
  final PdfDocumentRecord resumeDoc;
  final Uint8List hankoPngBytes;

  Future<void> dispose() async {
    container.dispose();
    await nativePdf.dispose();
    if (managedDir.existsSync()) {
      try {
        await managedDir.delete(recursive: true);
      } catch (_) {}
    }
  }
}

int _harnessRunSeq = 0;

Future<void> prewarmImageProviderInRealAsync(
  ImageProvider<Object> provider,
) async {
  final completer = Completer<void>();
  final stream = provider.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (ImageInfo _, bool _) {
      if (!completer.isCompleted) completer.complete();
      stream.removeListener(listener);
    },
    onError: (Object _, StackTrace? _) {
      if (!completer.isCompleted) completer.complete();
      stream.removeListener(listener);
    },
  );
  stream.addListener(listener);
  await completer.future.timeout(
    const Duration(milliseconds: 600),
    onTimeout: () {
      stream.removeListener(listener);
    },
  );
}

Future<void> prewarmAllShowcaseImages({
  required ShowcaseDocumentAssets showcaseAssets,
  required PreparedSlideHarness harness,
}) async {
  await prewarmImageProviderInRealAsync(
    const AssetImage('assets/images/app_logo.png'),
  );
  for (final path in showcaseAssets.pageImagePaths) {
    await prewarmImageProviderInRealAsync(FileImage(File(path)));
  }
  for (final bytes in showcaseAssets.pagePngBytes) {
    await prewarmImageProviderInRealAsync(MemoryImage(bytes));
  }
  await prewarmImageProviderInRealAsync(
    MemoryImage(showcaseAssets.signaturePngBytes),
  );
  await prewarmImageProviderInRealAsync(MemoryImage(harness.hankoPngBytes));
}

Future<PreparedSlideHarness> createPopulatedSlideContainer({
  required StoreLocaleSpec localeSpec,
  required int slideIndex,
  required ShowcaseDocumentAssets showcaseAssets,
  required TargetPlatform platform,
}) async {
  _harnessRunSeq += 1;
  SharedPreferences.setMockInitialValues(<String, Object>{
    PersistentOnboardingNotifier.prefsKey: true,
  });

  final workDir = await Directory.systemTemp.createTemp(
    'pdf_shot_work_${localeSpec.appCode}_$slideIndex',
  );
  final managedDir = Directory(p.join(workDir.path, 'managed_$_harnessRunSeq'));
  final stampsDir = Directory(p.join(workDir.path, 'stamps_$_harnessRunSeq'));
  final nativePdf = ScreenshotNativePdfPlatform(
    workingDirectory: Directory(p.join(workDir.path, 'native')),
    showcaseAssets: showcaseAssets,
  );

  final isDarkSlide = slideIndex == 7;
  final container = ProviderContainer(
    overrides: <Override>[
      targetPlatformOverrideProvider.overrideWithValue(platform),
      nativePdfPlatformProvider.overrideWithValue(nativePdf),
      proEntitlementStateProvider.overrideWith((ref) => true),
      initialOnboardingCompletedProvider.overrideWithValue(true),
      vaultAuthServiceProvider.overrideWithValue(
        _InstantUnlockVaultAuthService(),
      ),
      savedStampsDirectoryOverrideProvider.overrideWithValue(stampsDir),
      libraryDatabaseFactoryOverrideProvider.overrideWith(
        (ref) => createDatabaseFactoryFfi(noIsolate: true),
      ),
      libraryDatabasePathOverrideProvider
          .overrideWithValue(inMemoryDatabasePath),
      libraryManagedDirectoryOverrideProvider.overrideWithValue(managedDir),
    ],
  );

  await container
      .read(appThemeModeProvider.notifier)
      .setThemeMode(isDarkSlide ? ThemeMode.dark : ThemeMode.light);
  await container
      .read(appLocaleProvider.notifier)
      .setLocale(localeSpec.locale);

  final repo = container.read(documentLibraryRepositoryProvider);
  final seed1 = await nativePdf.seedSamplePdf(
    fileName: 'inv.pdf',
    pageCount: 4,
  );
  final seed2 = await nativePdf.seedSamplePdf(
    fileName: 'contract.pdf',
    pageCount: 6,
  );
  final seed3 = await nativePdf.seedSamplePdf(
    fileName: 'resume.pdf',
    pageCount: 6,
  );
  final seed4 = await nativePdf.seedSamplePdf(
    fileName: 'tax.pdf',
    pageCount: 5,
  );
  final seed5 = await nativePdf.seedSamplePdf(
    fileName: 'passport.pdf',
    pageCount: 3,
  );

  final resumeDoc = await repo.registerGeneratedPdf(
    filePath: seed3.path,
    title: localeSpec.seedDocs.docResume,
    sourceTool: DocumentSourceTool.compressed,
    pageCount: 6,
    fileSizeBytes: 15518925, // 14.8 MB source for Compressor!
    isEncrypted: false,
  );
  final contractDoc = await repo.registerGeneratedPdf(
    filePath: seed2.path,
    title: localeSpec.seedDocs.docContract,
    sourceTool: DocumentSourceTool.signedHanko,
    pageCount: 6,
    fileSizeBytes: 1843200,
    isEncrypted: false,
  );
  final invoiceDoc = await repo.registerGeneratedPdf(
    filePath: seed1.path,
    title: localeSpec.seedDocs.docInvoice,
    sourceTool: DocumentSourceTool.cameraScan,
    pageCount: 4,
    fileSizeBytes: 1258291,
    isEncrypted: false,
  );
  await repo.toggleFavorite(invoiceDoc.id);

  // Seed 2 confidential documents inside Private Vault for Slide 08!
  final taxDoc = await repo.registerGeneratedPdf(
    filePath: seed4.path,
    title: localeSpec.seedDocs.docTaxReturn,
    sourceTool: DocumentSourceTool.imported,
    pageCount: 5,
    fileSizeBytes: 2184000,
    isEncrypted: false,
  );
  final passportDoc = await repo.registerGeneratedPdf(
    filePath: seed5.path,
    title: localeSpec.seedDocs.docPassport,
    sourceTool: DocumentSourceTool.passwordLocked,
    pageCount: 3,
    fileSizeBytes: 964000,
    isEncrypted: true,
  );
  await repo.setDocumentVaulted(taxDoc.id, isVaulted: true);
  await repo.setDocumentVaulted(passportDoc.id, isVaulted: true);

  if (slideIndex == 7) {
    container.read(workspaceTabIndexProvider.notifier).state = 2; // Vault tab
  } else {
    container.read(workspaceTabIndexProvider.notifier).state = 0; // Studio tab
  }

  final hankoPng = await renderShowcaseHankoPng(localeSpec.seedDocs);

  final prepared = PreparedSlideHarness(
    container: container,
    nativePdf: nativePdf,
    managedDir: workDir,
    invoiceDoc: invoiceDoc,
    contractDoc: contractDoc,
    resumeDoc: resumeDoc,
    hankoPngBytes: hankoPng,
  );
  await prewarmAllShowcaseImages(
    showcaseAssets: showcaseAssets,
    harness: prepared,
  );
  return prepared;
}

Widget buildMountedInnerAppScreen({
  required PreparedSlideHarness harness,
  required ShowcaseDocumentAssets showcaseAssets,
  required StoreLocaleSpec localeSpec,
  required int slideIndex,
  required TargetPlatform platform,
  required Size innerLogicalSize,
  required EdgeInsets safePadding,
}) {
  final isIos = platform == TargetPlatform.iOS;
  final isDarkUi = slideIndex == 5 || slideIndex == 7;
  final theme = buildStudioInnerTheme(
    localeSpec: localeSpec,
    isDark: isDarkUi,
    platform: platform,
  );

  final Widget screenHome = switch (slideIndex) {
    0 => const WorkspaceShellScreen(),
    1 => ScanToPdfStudioScreen(
        initialImagePaths: showcaseAssets.pageImagePaths,
      ),
    2 => PdfCompressorScreen(initialDocument: harness.resumeDoc),
    3 => SignAndHankoStudioScreen(initialDocument: harness.contractDoc),
    4 => MergeSplitStudioScreen(
        initialDocument: harness.contractDoc,
        initialTabMode: MergeSplitTabMode.splitOrganize,
      ),
    5 => FourCornerCropEditorScreen(
        sourcePath: showcaseAssets.pageImagePaths.first,
        initialQuad: const NormalizedQuad(
          topLeft: Offset(0.08, 0.07),
          topRight: Offset(0.93, 0.10),
          bottomRight: Offset(0.95, 0.92),
          bottomLeft: Offset(0.06, 0.90),
        ),
        initialRotationQuarterTurns: 0,
        initialFilter: ScanFilterMode.magicContrast,
      ),
    6 => isIos
        ? PdfToImagesScreen(initialDocument: harness.invoiceDoc)
        : StylizedAndroidHomeWidgetsShowcase(
            localeSpec: localeSpec,
            topSafePadding: safePadding.top,
            bottomSafePadding: safePadding.bottom,
          ),
    _ => const WorkspaceShellScreen(),
  };

  return UncontrolledProviderScope(
    container: harness.container,
    child: MediaQuery(
      data: MediaQueryData(
        size: innerLogicalSize,
        padding: safePadding,
        viewPadding: safePadding,
        textScaler: TextScaler.noScaling,
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: localeSpec.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: theme,
        darkTheme: theme,
        themeMode: isDarkUi ? ThemeMode.dark : ThemeMode.light,
        home: screenHome,
      ),
    ),
  );
}

Future<void> driveSlideToHeroStateAndPrecache({
  required WidgetTester tester,
  required PreparedSlideHarness harness,
  required ShowcaseDocumentAssets showcaseAssets,
  required int slideIndex,
  required TargetPlatform platform,
}) async {
  final isIos = platform == TargetPlatform.iOS;

  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 35));
  });
  await tester.pumpAndSettle();

  if (slideIndex == 2) {
    // Trigger live compression so "14.8 MB -> 1.4 MB (Saved 90.5%!) < 2.0 MB Portal Ready" renders!
    final cta = find.byKey(const ValueKey<String>('compressor_run_cta_button'));
    if (cta.evaluate().isNotEmpty) {
      await tester.tap(cta);
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
    }
  } else if (slideIndex == 3) {
    // Place BOTH an executive fountain signature AND a vermilion Hanko seal onto the active contract page!
    final signElement = find.byType(SignAndHankoStudioScreen);
    if (signElement.evaluate().isNotEmpty) {
      final stampsRepo = harness.container.read(savedStampsRepositoryProvider);
      final savedSig = await tester.runAsync(() async {
        final asset = await stampsRepo.saveStamp(
          kind: SavedStampKind.signature,
          label: 'Signature',
          pngBytes: showcaseAssets.signaturePngBytes,
          aspectRatio: 2.75,
        );
        await prewarmImageProviderInRealAsync(FileImage(File(asset.pngPath)));
        return asset;
      });
      final savedHanko = await tester.runAsync(() async {
        final asset = await stampsRepo.saveStamp(
          kind: SavedStampKind.hanko,
          label: 'Hanko',
          pngBytes: harness.hankoPngBytes,
          aspectRatio: 1.0,
        );
        await prewarmImageProviderInRealAsync(FileImage(File(asset.pngPath)));
        return asset;
      });
      // Open Saved Stamps drawer twice to place Signature + Hanko authentically through the UI!
      final drawerBtn = find.byKey(
        const ValueKey<String>('sign_studio_saved_stamps_button'),
      );
      if (drawerBtn.evaluate().isNotEmpty && savedSig != null) {
        await tester.tap(drawerBtn);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pumpAndSettle();
        final sigTile = find.byKey(
          ValueKey<String>('saved_stamp_tile_${savedSig.id}'),
        );
        if (sigTile.evaluate().isNotEmpty) {
          await tester.runAsync(() async {
            await tester.tap(sigTile);
          });
          await tester.pumpAndSettle();
        }
      }
      if (drawerBtn.evaluate().isNotEmpty && savedHanko != null) {
        await tester.tap(drawerBtn);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pumpAndSettle();
        final hankoTile = find.byKey(
          ValueKey<String>('saved_stamp_tile_${savedHanko.id}'),
        );
        if (hankoTile.evaluate().isNotEmpty) {
          await tester.runAsync(() async {
            await tester.tap(hankoTile);
          });
          await tester.pumpAndSettle();
        }
      }
      // Position Vermilion Hanko (top layer ov_2) first, then Signature (ov_1)
      // proportionally to the active stage size so phone, foldable, and iPad 13"
      // all separate Signature and Seal cleanly without overlap.
      final stageFinder = find.byKey(
        const ValueKey<String>('sign_pdf_page_stage'),
      );
      final stageSize = stageFinder.evaluate().isNotEmpty
          ? tester.getSize(stageFinder)
          : const Size(360, 440);
      final dxHanko = (stageSize.width * 0.155).clamp(52.0, 165.0);
      final dxSig = -(stageSize.width * 0.165).clamp(56.0, 175.0);
      final dyTarget = (stageSize.height * 0.125).clamp(52.0, 130.0);

      final hankoOverlay = find.byKey(
        const ValueKey<String>('placed_overlay_ov_2'),
      );
      if (hankoOverlay.evaluate().isNotEmpty) {
        await tester.drag(hankoOverlay, Offset(dxHanko, dyTarget));
        await tester.pumpAndSettle();
      }
      final sigOverlay = find.byKey(
        const ValueKey<String>('placed_overlay_ov_1'),
      );
      if (sigOverlay.evaluate().isNotEmpty) {
        await tester.drag(sigOverlay, Offset(dxSig, dyTarget + 2));
        await tester.pumpAndSettle();
      }
      if (hankoOverlay.evaluate().isNotEmpty) {
        await tester.tap(hankoOverlay);
        await tester.pumpAndSettle();
      }
    }
  } else if (slideIndex == 4) {
    // Select pages 1 & 3 and rotate page 2 by 90° for rich visual variety
    final sel0 = find.byKey(const ValueKey<String>('organize_select_0'));
    final sel2 = find.byKey(const ValueKey<String>('organize_select_2'));
    final rot1 = find.byKey(const ValueKey<String>('organize_rotate_1'));
    if (sel0.evaluate().isNotEmpty) await tester.tap(sel0);
    if (sel2.evaluate().isNotEmpty) await tester.tap(sel2);
    if (rot1.evaluate().isNotEmpty) await tester.tap(rot1);
    await tester.pumpAndSettle();
  } else if (slideIndex == 6 && isIos) {
    // On iOS Slide 07 (300 DPI PDF-to-Images): select 300 DPI, convert, and save to Photos!
    final dpi300 = find.byKey(const ValueKey<String>('pdf_images_dpi_300'));
    if (dpi300.evaluate().isNotEmpty) {
      await tester.tap(dpi300);
      await tester.pumpAndSettle();
    }
    final convertBtn = find.byKey(
      const ValueKey<String>('pdf_images_convert_cta_button'),
    );
    if (convertBtn.evaluate().isNotEmpty) {
      await tester.runAsync(() async {
        await tester.tap(convertBtn);
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await tester.pumpAndSettle();
    }
    final savePhotosBtn = find.byKey(
      const ValueKey<String>('pdf_images_save_photos_button'),
    );
    if (savePhotosBtn.evaluate().isNotEmpty) {
      await tester.tap(savePhotosBtn);
      await tester.pumpAndSettle();
    }
  } else if (slideIndex == 7) {
    // Unlock Biometric Private Vault in Sleek Dark Mode so confidential PDFs are showcased!
    final unlockBtn = find.byKey(
      const ValueKey<String>('vault_unlock_cta_button'),
    );
    if (unlockBtn.evaluate().isNotEmpty) {
      await tester.tap(unlockBtn);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 35)),
      );
      await tester.pumpAndSettle();
    }
  }

  // Let any newly mounted async thumbnail tiles resolve before precaching images
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 35));
  });
  await tester.pumpAndSettle();

  // Precache every mounted Image widget with bounded timeout so FakeAsync never deadlocks!
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final imgWidget = element.widget as Image;
      await prewarmImageProviderInRealAsync(imgWidget.image);
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 40));

  expect(
    tester.takeException(),
    isNull,
    reason: 'Unexpected exception on slide $slideIndex (${platform.name})',
  );
}
