/// Formats a price with thousands separators and the currency code.
String formatPrice(double value, {String currency = 'EGP'}) {
  final String digits = value.round().toString();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final int fromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) {
      buffer.write(',');
    }
  }
  return '${buffer.toString()} $currency';
}

/// Generates a readable order reference, for example MK-231223-4821.
String generateOrderNumber([DateTime? now]) {
  final DateTime stamp = now ?? DateTime.now();
  final String date =
      '${stamp.year % 100}${_two(stamp.month)}${_two(stamp.day)}';
  final String tail = '${stamp.millisecondsSinceEpoch % 10000}'.padLeft(4, '0');
  return 'MK-$date-$tail';
}

String _two(int value) => value.toString().padLeft(2, '0');
