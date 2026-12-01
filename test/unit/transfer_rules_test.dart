// @instructor-only
// Reference suite for TransferRules, including regression tests for
// training defects D1, D2 and D3 (see instructor_docs/BUG_CATALOG.md).

import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/domain/rules/transfer_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_data.dart';

void main() {
  const rules = TransferRules();

  group('validateAmount (BR-TR-01)', () {
    test('accepts the smallest positive amount: 0.001 JOD', () {
      expect(rules.validateAmount(jod('0.001')), isNull);
    });

    test('D2 regression: rejects zero', () {
      expect(rules.validateAmount(jod('0')), TransferFailure.invalidAmount);
    });

    test('D2 regression: rejects negative amounts', () {
      expect(rules.validateAmount(jod('-10')), TransferFailure.invalidAmount);
      expect(rules.validateAmount(jod('-0.001')), TransferFailure.invalidAmount);
    });
  });

  group('validateBalance (BR-TR-04)', () {
    final source = testAccount(balance: '2500', available: '2450');

    test('accepts an amount equal to the available balance', () {
      expect(rules.validateBalance(source: source, amount: jod('2450')), isNull);
    });

    test('rejects 0.001 above the available balance', () {
      expect(
        rules.validateBalance(source: source, amount: jod('2450.001')),
        TransferFailure.insufficientFunds,
      );
    });

    test('D1 regression: uses AVAILABLE balance, not ledger balance', () {
      // 2,480 is below the ledger balance (2,500) but above available (2,450).
      expect(
        rules.validateBalance(source: source, amount: jod('2480')),
        TransferFailure.insufficientFunds,
      );
    });
  });

  group('validateDailyLimit (BR-TR-07, limit 5,000.000 JOD)', () {
    test('accepts when total reaches the limit exactly', () {
      expect(rules.validateDailyLimit(usedToday: jod('3500'), amount: jod('1500')), isNull);
    });

    test('rejects when total exceeds the limit by 0.001', () {
      expect(
        rules.validateDailyLimit(usedToday: jod('3500'), amount: jod('1500.001')),
        TransferFailure.dailyLimitExceeded,
      );
    });

    test('D3 regression: includes the new amount in the total', () {
      // Used 4,000 + new 2,000 = 6,000 > 5,000.
      expect(
        rules.validateDailyLimit(usedToday: jod('4000'), amount: jod('2000')),
        TransferFailure.dailyLimitExceeded,
      );
    });

    test('D3 regression: rejects any amount once the limit is fully used', () {
      expect(
        rules.validateDailyLimit(usedToday: jod('5000'), amount: jod('0.001')),
        TransferFailure.dailyLimitExceeded,
      );
    });

    test('a single transfer above the limit is rejected', () {
      expect(
        rules.validateDailyLimit(usedToday: jod('0'), amount: jod('5000.001')),
        TransferFailure.dailyLimitExceeded,
      );
    });
  });

  group('validateOwnTransfer', () {
    final source = testAccount(id: 'a', balance: '100');
    final jodTarget = testAccount(id: 'b', balance: '0');
    final usdTarget = testAccount(id: 'c', currency: Currency.usd, balance: '0');

    test('accepts a valid same-currency transfer', () {
      expect(
        rules.validateOwnTransfer(source: source, destination: jodTarget, amount: jod('10')),
        isNull,
      );
    });

    test('requires a destination', () {
      expect(
        rules.validateOwnTransfer(source: source, destination: null, amount: jod('10')),
        TransferFailure.destinationRequired,
      );
    });

    test('rejects transfer to the same account', () {
      expect(
        rules.validateOwnTransfer(source: source, destination: source, amount: jod('10')),
        TransferFailure.sameAccount,
      );
    });

    test('rejects different currencies', () {
      expect(
        rules.validateOwnTransfer(source: source, destination: usdTarget, amount: jod('10')),
        TransferFailure.currencyMismatch,
      );
    });

    test('checks the amount before anything else', () {
      expect(
        rules.validateOwnTransfer(source: source, destination: null, amount: jod('0')),
        TransferFailure.invalidAmount,
      );
    });
  });

  group('validateCliqTransfer', () {
    final source = testAccount(balance: '6000');

    test('accepts a valid JOD transfer within limit and balance', () {
      expect(
        rules.validateCliqTransfer(source: source, amount: jod('100'), usedToday: jod('0')),
        isNull,
      );
    });

    test('only JOD accounts can send CliQ transfers', () {
      final usdSource = testAccount(currency: Currency.usd, balance: '100');
      expect(
        rules.validateCliqTransfer(source: usdSource, amount: usd('10'), usedToday: jod('0')),
        TransferFailure.cliqCurrencyNotSupported,
      );
    });

    test('insufficient funds is reported before the daily limit', () {
      final poor = testAccount(balance: '50');
      expect(
        rules.validateCliqTransfer(source: poor, amount: jod('100'), usedToday: jod('5000')),
        TransferFailure.insufficientFunds,
      );
    });

    test('enforces the daily limit', () {
      expect(
        rules.validateCliqTransfer(source: source, amount: jod('2000'), usedToday: jod('4000')),
        TransferFailure.dailyLimitExceeded,
      );
    });
  });
}
