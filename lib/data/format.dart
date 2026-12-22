/// Format rupiah tanpa paket tambahan: 139700 -> "Rp139.700".
String rupiah(num value, {bool signed = false}) {
  final negative = value < 0;
  final digits = value.abs().round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
    buf.write(digits[i]);
  }
  final sign = negative ? '-' : (signed && value > 0 ? '+' : '');
  return '${sign}Rp$buf';
}

/// Parse teks input angka ("25.000", "Rp25.000") -> 25000.
int parseRupiah(String text) =>
    int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
