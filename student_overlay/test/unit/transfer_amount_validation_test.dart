// Session 1 exercise: Transfer amount validation
//
// Business requirement BR-TR-01 (docs/BUSINESS_REQUIREMENTS.md):
//   "The transfer amount must be greater than zero. The smallest JOD amount
//    is 0.001 (1 fils); the smallest USD amount is 0.01 (1 cent)."
//
// Your tasks:
//   1. Read the example test below and run it:
//        flutter test test/unit/transfer_amount_validation_test.dart
//   2. Implement every TODO test. Use the Arrange / Act / Assert pattern.
//   3. Run the file again. If a test fails, decide: is the TEST wrong, or
//      is the APPLICATION wrong? Write down your conclusion.
//
// Hints:
//   * const Money(1, Currency.jod)  is 0.001 JOD
//   * rules.validateAmount(amount) returns null when the amount is valid,
//     or a TransferFailure explaining why it is not.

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
    // Example - already complete.
    test('accepts a normal amount', () {
      // Arrange
      final amount = Money.parse('25.000', Currency.jod);

      // Act
      final result = rules.validateAmount(amount);

      // Assert
      expect(result, isNull);
    });

    test('accepts the smallest JOD amount: 0.001 (1 fils)', () {
      // TODO: implement
    }, skip: 'TODO');

    test('accepts the smallest USD amount: 0.01 (1 cent)', () {
      // TODO: implement
    }, skip: 'TODO');

    test('rejects zero', () {
      // TODO: implement. Expected result: TransferFailure.invalidAmount
    }, skip: 'TODO');

    test('rejects a negative amount', () {
      // TODO: implement. Expected result: TransferFailure.invalidAmount
    }, skip: 'TODO');
  });

  group('Amount parsing feeding validation', () {
    test('"0.0001" JOD is not a valid amount (too many decimals)', () {
      // TODO: implement using Money.tryParse
    }, skip: 'TODO');

    test('"10.50" USD is valid', () {
      // TODO: implement using Money.tryParse
    }, skip: 'TODO');
  });
}
