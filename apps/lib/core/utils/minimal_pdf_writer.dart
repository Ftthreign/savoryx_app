import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Pure Dart lightweight PDF 1.4 encoder generating a valid single-page A4 document
/// containing a compressed `/FlateDecode` RGB raster image (0 external dependencies).
abstract final class MinimalPdfWriter {
  /// Standard A4 portrait page dimensions in PDF points (72 DPI).
  static const int a4WidthPoints = 595;
  static const int a4HeightPoints = 842;
  static const int pageMarginPoints = 36;

  /// Builds a valid PDF 1.4 binary embedding an RGBA pixel buffer centered on A4 portrait.
  static Uint8List buildSinglePageImagePdf({
    required Uint8List rgbaBytes,
    required int imageWidth,
    required int imageHeight,
  }) {
    if (imageWidth <= 0 || imageHeight <= 0) {
      throw ArgumentError('Image dimensions must be positive.');
    }
    final int expectedBytes = imageWidth * imageHeight * 4;
    if (rgbaBytes.length != expectedBytes) {
      throw ArgumentError(
        'RGBA byte length (${rgbaBytes.length}) does not match $imageWidth x $imageHeight x 4 ($expectedBytes).',
      );
    }

    // Flatten RGBA onto solid light clay/white background into 24-bit RGB stream.
    final Uint8List rgbBytes = Uint8List(imageWidth * imageHeight * 3);
    int src = 0;
    int dst = 0;
    while (src < expectedBytes) {
      final int r = rgbaBytes[src];
      final int g = rgbaBytes[src + 1];
      final int b = rgbaBytes[src + 2];
      final int a = rgbaBytes[src + 3];
      if (a == 255) {
        rgbBytes[dst] = r;
        rgbBytes[dst + 1] = g;
        rgbBytes[dst + 2] = b;
      } else {
        final int invA = 255 - a;
        rgbBytes[dst] = ((r * a) + (255 * invA)) ~/ 255;
        rgbBytes[dst + 1] = ((g * a) + (255 * invA)) ~/ 255;
        rgbBytes[dst + 2] = ((b * a) + (255 * invA)) ~/ 255;
      }
      src += 4;
      dst += 3;
    }

    final Uint8List compressedRgb = Uint8List.fromList(zlib.encode(rgbBytes));

    // Compute integer fitted box inside A4 margins preserving aspect ratio.
    const int maxDrawW = a4WidthPoints - (pageMarginPoints * 2);
    const int maxDrawH = a4HeightPoints - (pageMarginPoints * 2);

    int drawW = maxDrawW;
    int drawH = (imageHeight * drawW) ~/ imageWidth;
    if (drawH > maxDrawH) {
      drawH = maxDrawH;
      drawW = (imageWidth * drawH) ~/ imageHeight;
    }
    if (drawW <= 0) drawW = 1;
    if (drawH <= 0) drawH = 1;

    final int offsetX = (a4WidthPoints - drawW) ~/ 2;
    final int offsetY = a4HeightPoints - pageMarginPoints - drawH;

    final String contentCommand = 'q\n$drawW 0 0 $drawH $offsetX $offsetY cm\n/Im0 Do\nQ\n';
    final Uint8List contentBytes = Uint8List.fromList(ascii.encode(contentCommand));

    final BytesBuilder out = BytesBuilder(copy: false);
    final List<int> offsets = <int>[0]; // Object 0 is free entry.

    void writeAscii(String text) {
      out.add(ascii.encode(text));
    }

    void startObject(int objNumber) {
      offsets.add(out.length);
      writeAscii('$objNumber 0 obj\n');
    }

    // PDF Header with binary marker comment.
    writeAscii('%PDF-1.4\n');
    out.add(const <int>[0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);

    // 1: Catalog
    startObject(1);
    writeAscii('<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');

    // 2: Pages
    startObject(2);
    writeAscii('<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n');

    // 3: Single Page
    startObject(3);
    writeAscii(
      '<< /Type /Page /Parent 2 0 R '
      '/MediaBox [0 0 $a4WidthPoints $a4HeightPoints] '
      '/Resources << /XObject << /Im0 4 0 R >> >> '
      '/Contents 5 0 R >>\nendobj\n',
    );

    // 4: Image XObject
    startObject(4);
    writeAscii(
      '<< /Type /XObject /Subtype /Image '
      '/Width $imageWidth /Height $imageHeight '
      '/ColorSpace /DeviceRGB /BitsPerComponent 8 '
      '/Filter /FlateDecode /Length ${compressedRgb.length} >>\n'
      'stream\n',
    );
    out.add(compressedRgb);
    writeAscii('\nendstream\nendobj\n');

    // 5: Page Content Stream
    startObject(5);
    writeAscii('<< /Length ${contentBytes.length} >>\nstream\n');
    out.add(contentBytes);
    writeAscii('endstream\nendobj\n');

    // Cross-reference table
    final int xrefOffset = out.length;
    writeAscii('xref\n0 ${offsets.length}\n');
    writeAscii('0000000000 65535 f \n');
    for (int i = 1; i < offsets.length; i++) {
      final String padded = offsets[i].toString().padLeft(10, '0');
      writeAscii('$padded 00000 n \n');
    }

    // Trailer
    writeAscii(
      'trailer\n'
      '<< /Size ${offsets.length} /Root 1 0 R >>\n'
      'startxref\n'
      '$xrefOffset\n'
      '%%EOF\n',
    );

    return out.takeBytes();
  }
}
