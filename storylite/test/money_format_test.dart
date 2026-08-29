import 'package:flutter_test/flutter_test.dart';
import 'package:storylite/core/utils/money.dart';

void main() {
  group('formatEtb', () {
    test('groups thousands with commas and keeps two decimals', () {
      expect(formatEtb(100000000), 'ETB 1,000,000.00');
      expect(formatEtb(123456789), 'ETB 1,234,567.89');
      expect(formatEtb(1000), 'ETB 10.00');
      expect(formatEtb(0), 'ETB 0.00');
    });

    test('formats negatives and large values', () {
      expect(formatEtb(-150), 'ETB -1.50');
      expect(formatEtb(-123456789), 'ETB -1,234,567.89');
    });

    test('toMinorUnits/fromMinorUnits round-trip', () {
      expect(toMinorUnits(1234.56), 123456);
      expect(fromMinorUnits(123456), 1234.56);
    });
  });
}
