/// Parser teks struk (murni Dart, tanpa dependensi Flutter) supaya mudah diuji.
class ParsedItem {
  const ParsedItem(this.name, this.qty, this.unitPrice);
  final String name;
  final int qty;
  final int unitPrice;
}

class ParsedReceipt {
  const ParsedReceipt({required this.items, required this.fee, this.total});

  final List<ParsedItem> items;

  /// Pajak + service charge dalam rupiah (0 jika tidak terbaca).
  final int fee;

  /// Total yang tercetak di struk (jika terbaca), untuk pembanding.
  final int? total;

  bool get isEmpty => items.isEmpty;
}

class ReceiptParser {
  ReceiptParser._();

  static final _number = RegExp(r'(?<![\d])(\d{1,3}(?:[.,]\d{3})+|\d{3,})(?![\d])');
  static final _skip = RegExp(
      r'(sub\s*total|subtotal|tunai|cash|kembali|change|bayar|kartu|card|debit|kredit|qris|diskon|discount|rounding|pembulatan|no\.?\s|nota|meja|table|kasir|tgl|tanggal|jam|npwp|telp|terima kasih|thank)',
      caseSensitive: false);
  static final _fee = RegExp(r'(pajak|tax|ppn|pb1|service|servis|biaya layanan)',
      caseSensitive: false);
  static final _totalKey = RegExp(r'^\s*(grand\s*)?total', caseSensitive: false);
  static final _leadingQty = RegExp(r'^\s*(\d{1,2})\s*[xX]?\s+(?=\D)');
  static final _trailingQty = RegExp(r'\s+[xX]\s*(\d{1,2})\s*$');

  static int _toInt(String s) => int.parse(s.replaceAll(RegExp(r'[.,]'), ''));

  /// [rows]: satu string per baris visual struk, dari atas ke bawah.
  static ParsedReceipt parse(List<String> rows) {
    final items = <ParsedItem>[];
    var fee = 0;
    int? total;

    for (final raw in rows) {
      final row = raw.trim();
      if (row.isEmpty) continue;
      final matches = _number.allMatches(row).toList();
      if (matches.isEmpty) continue;
      final amount = _toInt(matches.last.group(1)!);

      if (_totalKey.hasMatch(row) && !_skip.hasMatch(row)) {
        total = amount;
        continue;
      }
      if (_fee.hasMatch(row)) {
        // "Pajak 10% 12.700": abaikan persen, ambil angka terakhir.
        fee += amount;
        continue;
      }
      if (_skip.hasMatch(row)) continue;

      var name = row.substring(0, matches.last.start).trim();
      // Buang harga satuan yang mungkin ada di tengah ("2 x 28.000 56.000").
      name = name.replaceAll(_number, '').replaceAll(RegExp(r'[Rr][Pp]\.?'), '');
      var qty = 1;
      final lead = _leadingQty.firstMatch(name);
      if (lead != null) {
        qty = int.parse(lead.group(1)!);
        name = name.substring(lead.end);
      } else {
        final trail = _trailingQty.firstMatch(name);
        if (trail != null) {
          qty = int.parse(trail.group(1)!);
          name = name.substring(0, trail.start);
        }
      }
      name = name.replaceAll(RegExp(r'[^\p{L}\p{N}\s\-\.\/&]', unicode: true), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .replaceAll(RegExp(r'^[\s\-\.x]+|[\s\-\.]+$'), '')
          .trim();
      if (name.length < 2 || qty < 1 || amount < 500) continue;
      // Angka di struk umumnya total baris; bagi qty untuk harga satuan.
      items.add(ParsedItem(name, qty, (amount / qty).round()));
    }
    return ParsedReceipt(items: items, fee: fee, total: total);
  }
}
