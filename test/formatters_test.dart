import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/core/utils/formatters.dart';

void main() {
  group('formatPrice', () {
    test('adds thousands separators', () {
      expect(formatPrice(1299), '1,299 EGP');
      expect(formatPrice(950), '950 EGP');
      expect(formatPrice(24500), '24,500 EGP');
    });
  });

  group('generateOrderNumber', () {
    test('reads MK-date-tail', () {
      final String number = generateOrderNumber(DateTime(2026, 12, 23));
      expect(number.startsWith('MK-261223-'), isTrue);
      expect(number.length, 14);
    });
  });
}
