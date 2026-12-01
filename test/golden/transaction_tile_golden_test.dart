// @instructor-only
// SOLUTION - Session 6: golden test for history rows (all three statuses).
@Tags(['golden'])
library;

import 'package:banking_lab/data/api/seed_data.dart';
import 'package:banking_lab/domain/models/bank_transaction.dart';
import 'package:banking_lab/features/history/history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_data.dart';
import 'golden_harness.dart';

void main() {
  final accounts = SeedData.accounts();
  final rows = [
    testTransaction(id: 'a', status: TransactionStatus.success, amount: '25'),
    testTransaction(id: 'b', status: TransactionStatus.pending, amount: '1500'),
    testTransaction(id: 'c', status: TransactionStatus.failed, amount: '75.5', type: TransactionType.ownTransfer),
  ];

  for (final variant in GoldenVariant.values) {
    testWidgets('TransactionTile ${variant.suffix}', (tester) async {
      await pumpGolden(
        tester,
        SizedBox(
          width: 380,
          child: Material(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final t in rows) TransactionTile(transaction: t, accounts: accounts),
              ],
            ),
          ),
        ),
        variant: variant,
        surface: const Size(420, 320),
      );

      await expectLater(
        find.byKey(goldenKey),
        matchesGoldenFile('goldens/transaction_tile_${variant.suffix}.png'),
      );
    });
  }
}
