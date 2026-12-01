// @instructor-only
// SOLUTION for the Session 1 exercise "Transfer amount validation".
// Students receive a starter version of this file (student_overlay/).
// Against the student edition, the two "rejects ..." tests FAIL: that is
// defect D2 being discovered.

import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/core/money/money.dart';
import 'package:banking_lab/domain/rules/transfer_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TransferRules rules;

  setUp(() {
    rules = const TransferRules();
  });

  group('Transfer amount validation (BR-TR-01)', () {
    test('accepts a normal amount', () {
      final amount = Money.parse('25.000', Currency.jod);
      expect(rules.validateAmount(amount), isNull);
    });

    test('accepts the smallest JOD amount: 0.001 (1 fils)', () {
      expect(rules.validateAmount(const Money(1, Currency.jod)), isNull);
    });

    test('accepts the smallest USD amount: 0.01 (1 cent)', () {
      expect(rules.validateAmount(const Money(1, Currency.usd)), isNull);
    });

    test('rejects zero', () {
      expect(rules.validateAmount(const Money(0, Currency.jod)), TransferFailure.invalidAmount);
    });

    test('rejects a negative amount', () {
      expect(rules.validateAmount(const Money(-1, Currency.jod)), TransferFailure.invalidAmount);
    });
  });

  group('Amount parsing feeding validation', () {
    test('"0.0001" JOD is not a valid amount (too many decimals)', () {
      expect(Money.tryParse('0.0001', Currency.jod), isNull);
    });

    test('"10.50" USD is valid', () {
      expect(Money.tryParse('10.50', Currency.usd), const Money(1050, Currency.usd));
    });
  });
}
