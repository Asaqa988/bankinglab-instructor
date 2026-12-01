// Session 2 starter: TransferRules
//
// Read docs/BUSINESS_REQUIREMENTS.md (BR-TR-01 .. BR-TR-07) and turn each
// rule into tests. Use boundary value analysis: for every limit, test
// just below, exactly at, and just above it.

import 'package:banking_lab/domain/rules/transfer_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_data.dart';

void main() {
  const rules = TransferRules();

  group('validateBalance (BR-TR-04)', () {
    test('accepts an amount equal to the available balance', () {
      final source = testAccount(balance: '1000');
      expect(rules.validateBalance(source: source, amount: jod('1000')), isNull);
    });

    // TODO: just above the available balance
    // TODO: an account with a hold (balance != available) - which one counts?
  });

  group('validateDailyLimit (BR-TR-07)', () {
    // TODO: below the limit
    // TODO: exactly at the limit
    // TODO: 0.001 above the limit
  });
}
