import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

/// Generates valid 16×16 8-bit RGBA PNG files on disk for deterministic
/// `Image.file` widget tests without external asset dependencies.
abstract final class TestPngGenerator {
  static Uint8List build16x16RgbaPng({
    int red = 242,
    int green = 245,
    int blue = 250,
  }) {
    const width = 16;
    const height = 16;

    // Each scanline begins with filter byte 0 followed by 16 * 4 RGBA bytes.
    final rawScanlines = BytesBuilder(copy: false);
    for (var y = 0; y < height; y++) {
      rawScanlines.addByte(0); // filter type: None
      for (var x = 0; x < width; x++) {
        final isBorder = x == 0 || y == 0 || x == width - 1 || y == height - 1;
        rawScanlines.addByte(isBorder ? 30 : red);
        rawScanlines.addByte(isBorder ? 41 : green);
        rawScanlines.addByte(isBorder ? 59 : blue);
        rawScanlines.addByte(255);
      }
    }

    final compressedIdat =
        Uint8List.fromList(ZLibEncoder().encode(rawScanlines.toBytes()));

    final ihdr = ByteData(13)
      ..setUint32(0, width)
      ..setUint32(4, height)
      ..setUint8(8, 8) // bit depth
      ..setUint8(9, 6) // color type: RGBA
      ..setUint8(10, 0) // compression
      ..setUint8(11, 0) // filter
      ..setUint8(12, 0); // interlace

    final out = BytesBuilder(copy: false)
      ..add(const <int>[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
    _writeChunk(out, 'IHDR', ihdr.buffer.asUint8List());
    _writeChunk(out, 'IDAT', compressedIdat);
    _writeChunk(out, 'IEND', Uint8List(0));
    return out.toBytes();
  }

  static List<String> writeTempPngPages(
    Directory directory, {
    int count = 3,
  }) {
    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }
    final paths = <String>[];
    for (var i = 0; i < count; i++) {
      final path = p.join(directory.path, 'mock_page_${i + 1}.png');
      final png = build16x16RgbaPng(
        red: (230 - i * 25).clamp(40, 250),
        green: (240 - i * 15).clamp(40, 250),
        blue: 250,
      );
      File(path).writeAsBytesSync(png, flush: true);
      paths.add(path);
    }
    return paths;
  }

  static void _writeChunk(BytesBuilder out, String type, Uint8List data) {
    final typeBytes = Uint8List.fromList(ascii.encode(type));
    final lenData = ByteData(4)..setUint32(0, data.length);
    out
      ..add(lenData.buffer.asUint8List())
      ..add(typeBytes)
      ..add(data);

    final crcPayload = Uint8List(typeBytes.length + data.length)
      ..setRange(0, typeBytes.length, typeBytes)
      ..setRange(typeBytes.length, typeBytes.length + data.length, data);
    final crc = getCrc32(crcPayload);
    final crcData = ByteData(4)..setUint32(0, crc);
    out.add(crcData.buffer.asUint8List());
  }
}
