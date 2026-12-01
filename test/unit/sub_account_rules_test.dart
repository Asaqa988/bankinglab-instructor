// @instructor-only
// Reference suite for SubAccountRules, including the D6 regression test.

import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/domain/models/account.dart';
import 'package:banking_lab/domain/rules/sub_account_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_data.dart';

void main() {
  const rules = SubAccountRules();
  final currentJod = testAccount(id: 'a', type: AccountType.current, currency: Currency.jod, balance: '100');
  final savingsJod = testAccount(id: 'b', type: AccountType.savings, currency: Currency.jod, balance: '0');

  group('eligibility (BR-SA-04)', () {
    test('eligible with at least one positive available balance', () {
      expect(rules.isEligible([currentJod, savingsJod]), isTrue);
    });

    test('not eligible without accounts', () {
      expect(
        rules.validate(existing: const [], type: AccountType.savings, currency: Currency.usd),
        OpenAccountFailure.notEligible,
      );
    });

    test('not eligible when every available balance is zero', () {
      expect(rules.isEligible([savingsJod]), isFalse);
    });

    test('a hold that makes available zero means not eligible', () {
      final held = testAccount(balance: '50', available: '0');
      expect(rules.isEligible([held]), isFalse);
    });
  });

  group('duplicates (BR-SA-03)', () {
    test('D6 regression: rejects the same type AND currency', () {
      expect(
        rules.validate(existing: [currentJod], type: AccountType.current, currency: Currency.jod),
        OpenAccountFailure.duplicateAccount,
      );
    });

    test('allows the same type in another currency', () {
      expect(
        rules.validate(existing: [currentJod], type: AccountType.current, currency: Currency.usd),
        isNull,
      );
    });

    test('allows another type in the same currency', () {
      expect(
        rules.validate(existing: [currentJod], type: AccountType.savings, currency: Currency.jod),
        isNull,
      );
    });

    test('eligibility is checked before duplicates', () {
      expect(
        rules.validate(existing: [savingsJod], type: AccountType.savings, currency: Currency.jod),
        OpenAccountFailure.notEligible,
      );
    });
  });
}
