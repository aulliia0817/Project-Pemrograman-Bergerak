import 'dart:math' as math;
import 'dart:ui' show Rect;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'receipt_parser.dart';

/// OCR di perangkat (ML Kit) lalu parsing menjadi item struk.
class ReceiptScanner {
  Future<ParsedReceipt> scan(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final result =
          await recognizer.processImage(InputImage.fromFilePath(imagePath));
      final lines = <_L>[];
      for (final b in result.blocks) {
        for (final l in b.lines) {
          lines.add(_L(l.text, l.boundingBox));
        }
      }
      return ReceiptParser.parse(_toRows(lines));
    } finally {
      await recognizer.close();
    }
  }

  /// Nama dan harga sering terbaca sebagai blok terpisah; gabungkan yang
  /// sejajar secara vertikal menjadi satu baris, urut kiri ke kanan.
  static List<String> _toRows(List<_L> lines) {
    if (lines.isEmpty) return const [];
    final heights = lines.map((l) => l.box.height).toList()..sort();
    final tol = math.max(4.0, heights[heights.length ~/ 2] * 0.6);
    lines.sort((a, b) => a.box.center.dy.compareTo(b.box.center.dy));
    final rows = <List<_L>>[];
    for (final l in lines) {
      if (rows.isNotEmpty &&
          (l.box.center.dy - rows.last.first.box.center.dy).abs() <= tol) {
        rows.last.add(l);
      } else {
        rows.add([l]);
      }
    }
    return [
      for (final r in rows)
        (r..sort((a, b) => a.box.left.compareTo(b.box.left)))
            .map((l) => l.text)
            .join(' ')
    ];
  }
}

class _L {
  _L(this.text, this.box);
  final String text;
  final Rect box;
}
