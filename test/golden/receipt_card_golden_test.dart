// @instructor-only
// SOLUTION - Session 6: golden test for the digital receipt.
@Tags(['golden'])
library;

import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/core/money/money.dart';
import 'package:banking_lab/domain/models/bank_transaction.dart';
import 'package:banking_lab/features/transfers/widgets/receipt_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_harness.dart';

void main() {
  // Fixed values only: no DateTime.now(), no random ids.
  final transaction = BankTransaction(
    id: 'tx-golden',
    reference: 'BL00001234',
    type: TransactionType.cliq,
    status: TransactionStatus.success,
    amount: const Money(25000, Currency.jod),
    fromAccountId: 'acc-current-jod',
    counterpartyName: 'Ahmad Saleh',
    counterpartyId: 'AHMAD',
    createdAt: DateTime(2026, 12, 1, 10, 30),
  );

  for (final variant in GoldenVariant.values) {
    testWidgets('ReceiptCard ${variant.suffix}', (tester) async {
      await pumpGolden(
        tester,
        SizedBox(
          width: 360,
          child: ReceiptCard(
            transaction: transaction,
            fromLabel: 'Current •••• 2001',
            toLabel: 'Ahmad Saleh (AHMAD)',
          ),
        ),
        variant: variant,
        surface: const Size(400, 560),
      );

      await expectLater(
        find.byKey(goldenKey),
        matchesGoldenFile('goldens/receipt_card_${variant.suffix}.png'),
      );
    });
  }

  testWidgets('ReceiptCard pending (en_light)', (tester) async {
    final pending = BankTransaction(
      id: transaction.id,
      reference: transaction.reference,
      type: transaction.type,
      status: TransactionStatus.pending,
      amount: transaction.amount,
      fromAccountId: transaction.fromAccountId,
      counterpartyName: transaction.counterpartyName,
      counterpartyId: transaction.counterpartyId,
      createdAt: transaction.createdAt,
    );
    await pumpGolden(
      tester,
      SizedBox(
        width: 360,
        child: ReceiptCard(transaction: pending, fromLabel: 'Current •••• 2001', toLabel: 'Ahmad Saleh (AHMAD)'),
      ),
      variant: GoldenVariant.enLight,
      surface: const Size(400, 560),
    );

    await expectLater(find.byKey(goldenKey), matchesGoldenFile('goldens/receipt_card_pending_en_light.png'));
  });
}
