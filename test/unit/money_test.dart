// Session 1 live-coding example: a first unit test suite.
//
// Run with:  flutter test test/unit/money_test.dart

import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money.tryParse', () {
    test('parses a whole JOD amount into fils (3 decimals)', () {
      // Arrange
      const input = '12';

      // Act
      final money = Money.tryParse(input, Currency.jod);

      // Assert
      expect(money, const Money(12000, Currency.jod));
    });

    test('parses JOD with 3 decimal places', () {
      expect(Money.tryParse('12.345', Currency.jod), const Money(12345, Currency.jod));
    });

    test('pads missing decimals: 12.5 JOD is 12,500 fils', () {
      expect(Money.tryParse('12.5', Currency.jod)?.minor, 12500);
    });

    test('rejects more decimals than the currency allows', () {
      expect(Money.tryParse('1.0001', Currency.jod), isNull);
      expect(Money.tryParse('1.001', Currency.usd), isNull);
    });

    test('accepts thousands separators', () {
      expect(Money.tryParse('1,250.750', Currency.jod)?.minor, 1250750);
    });

    test('parses negative amounts (validation is a separate concern)', () {
      expect(Money.tryParse('-5', Currency.jod)?.minor, -5000);
    });

    test('returns null for text that is not a number', () {
      for (final input in ['', 'abc', '1.2.3', '١٠', ' . ']) {
        expect(Money.tryParse(input, Currency.jod), isNull, reason: 'input: "$input"');
      }
    });
  });

  group('Money formatting', () {
    test('formats JOD with 3 decimals and grouping', () {
      expect(const Money(1250750, Currency.jod).format(), 'JOD 1,250.750');
    });

    test('formats USD with 2 decimals', () {
      expect(const Money(5, Currency.usd).format(), 'USD 0.05');
    });

    test('formats negative amounts', () {
      expect(const Money(-1500, Currency.jod).amountText, '-1.500');
    });
  });

  group('Money arithmetic', () {
    test('adds and subtracts without floating-point errors', () {
      // 0.1 + 0.2 == 0.30000000000000004 with doubles. Not with Money.
      final sum = Money.parse('0.1', Currency.jod) + Money.parse('0.2', Currency.jod);
      expect(sum, Money.parse('0.3', Currency.jod));
    });

    test('compares amounts', () {
      final small = Money.parse('1', Currency.jod);
      final big = Money.parse('2', Currency.jod);
      expect(big > small, isTrue);
      expect(small <= small, isTrue);
    });

    test('refuses to mix currencies', () {
      expect(
        () => Money.parse('1', Currency.jod) + Money.parse('1', Currency.usd),
        throwsArgumentError,
      );
    });
  });
}
