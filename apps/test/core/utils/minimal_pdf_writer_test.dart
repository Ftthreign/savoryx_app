import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:savoryx/core/utils/minimal_pdf_writer.dart';

void main() {
  group('MinimalPdfWriter Pure-Dart PDF 1.4 Tests (Task #110)', () {
    test('builds structurally valid single-page PDF 1.4 with FlateDecode RGB image',
        () {
      // 4x3 RGBA pixels including translucent alpha channel.
      const int width = 4;
      const int height = 3;
      final rgba = Uint8List(width * height * 4);
      for (int i = 0; i < rgba.length; i += 4) {
        rgba[i] = 0x8D;
        rgba[i + 1] = 0xB3;
        rgba[i + 2] = 0x55;
        rgba[i + 3] = i == 0 ? 128 : 255;
      }

      final pdfBytes = MinimalPdfWriter.buildSinglePageImagePdf(
        rgbaBytes: rgba,
        imageWidth: width,
        imageHeight: height,
      );

      final text = latin1.decode(pdfBytes);
      expect(text.startsWith('%PDF-1.4\n'), isTrue);
      expect(text, contains('/Type /Catalog /Pages 2 0 R'));
      expect(text, contains('/Type /Page /Parent 2 0 R /MediaBox [0 0 595 842]'));
      expect(
        text,
        contains('/Type /XObject /Subtype /Image /Width 4 /Height 3'),
      );
      expect(text, contains('/ColorSpace /DeviceRGB /BitsPerComponent 8'));
      expect(text, contains('/Filter /FlateDecode'));
      expect(text, contains('xref\n0 6\n'));
      expect(text, contains('startxref\n'));
      expect(text.trimRight().endsWith('%%EOF'), isTrue);
    });

    test('clamps tall portrait image height within A4 printable bounds', () {
      const int width = 2;
      const int height = 10;
      final rgba = Uint8List(width * height * 4)..fillRange(0, width * height * 4, 255);

      final pdfBytes = MinimalPdfWriter.buildSinglePageImagePdf(
        rgbaBytes: rgba,
        imageWidth: width,
        imageHeight: height,
      );

      final text = latin1.decode(pdfBytes);
      // Max printable height = 842 - 72 = 770; drawW = (2 * 770) ~/ 10 = 154.
      expect(text, contains('154 0 0 770 '));
    });

    test('rejects non-positive dimensions or mismatched RGBA byte length', () {
      expect(
        () => MinimalPdfWriter.buildSinglePageImagePdf(
          rgbaBytes: Uint8List(4),
          imageWidth: 0,
          imageHeight: 1,
        ),
        throwsArgumentError,
      );
      expect(
        () => MinimalPdfWriter.buildSinglePageImagePdf(
          rgbaBytes: Uint8List(10),
          imageWidth: 2,
          imageHeight: 2,
        ),
        throwsArgumentError,
      );
    });
  });
}
