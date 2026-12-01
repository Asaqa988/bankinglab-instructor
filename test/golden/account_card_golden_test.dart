// Session 6 live-coding example: golden test for the balance card.
//
// Create / update the reference images:
//   flutter test --update-goldens test/golden
// Compare against them:
//   flutter test test/golden
@Tags(['golden'])
library;

import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/core/money/money.dart';
import 'package:banking_lab/domain/models/account.dart';
import 'package:banking_lab/features/accounts/widgets/account_card.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_harness.dart';

void main() {
  // A card WITH a hold, so the "Current balance" line is also captured.
  const account = Account(
    id: 'acc-golden',
    number: 'JO71BLAB0000000010012001',
    type: AccountType.current,
    currency: Currency.jod,
    balance: Money(2500000, Currency.jod),
    availableBalance: Money(2450000, Currency.jod),
  );

  for (final variant in GoldenVariant.values) {
    testWidgets('AccountCard ${variant.suffix}', (tester) async {
      await pumpGolden(tester, const AccountCard(account: account), variant: variant);

      await expectLater(
        find.byKey(goldenKey),
        matchesGoldenFile('goldens/account_card_${variant.suffix}.png'),
      );
    });
  }
}
