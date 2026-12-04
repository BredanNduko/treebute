import 'package:flutter_test/flutter_test.dart';
import 'package:treebute/logic/money.dart';

void main() {
  group('titheOf', () {
    test('is 10% by default', () {
      expect(titheOf(25000), 2500);
      expect(titheOf(1234.56), 123.46);
    });

    test('supports a custom percentage', () {
      expect(titheOf(1000, percent: 12.5), 125);
    });
  });

  group('splitBudget', () {
    test('takes the tithe first, then 50/30/20', () {
      final split = splitBudget(10000);
      expect(split.tithe, 1000);
      expect(split.needs, 4500);
      expect(split.wants, 2700);
      expect(split.savings, 1800);
    });

    test('parts always add up to the total', () {
      for (final amount in [1.0, 333.33, 999.99, 12345.67, 1000001.0]) {
        final s = splitBudget(amount);
        expect(s.tithe + s.needs + s.wants + s.savings, closeTo(amount, 0.011), reason: '$amount');
      }
    });
  });

  group('parseAmount', () {
    test('accepts commas and spaces', () {
      expect(parseAmount('12,500'), 12500);
      expect(parseAmount(' 1 000.50 '), 1000.5);
    });

    test('rejects empty, zero, negative and junk', () {
      for (final bad in [null, '', '  ', '0', '-5', 'abc', '1.2.3']) {
        expect(parseAmount(bad), isNull, reason: '$bad');
      }
    });
  });

  group('normalizeKenyanPhone', () {
    test('normalises common formats', () {
      expect(normalizeKenyanPhone('0712 345 678'), '254712345678');
      expect(normalizeKenyanPhone('+254 712-345-678'), '254712345678');
      expect(normalizeKenyanPhone('254712345678'), '254712345678');
      expect(normalizeKenyanPhone('712345678'), '254712345678');
      expect(normalizeKenyanPhone('0110 123 456'), '254110123456');
    });

    test('rejects numbers that are not Kenyan mobiles', () {
      for (final bad in [null, '', '12345', '0212345678', '+1 415 555 0100', '25471234567']) {
        expect(normalizeKenyanPhone(bad), isNull, reason: '$bad');
      }
    });
  });

  group('formatKsh', () {
    test('adds thousands separators and two decimals', () {
      expect(formatKsh(0), 'KSH 0.00');
      expect(formatKsh(100), 'KSH 100.00');
      expect(formatKsh(1234.5), 'KSH 1,234.50');
      expect(formatKsh(1234567.891), 'KSH 1,234,567.89');
      expect(formatKsh(-2500), '-KSH 2,500.00');
    });
  });

  test('formatDate', () {
    expect(formatDate(DateTime(2026, 12, 2, 9, 5)), '2 Dec 2026, 09:05');
  });
}
