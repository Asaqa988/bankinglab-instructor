// @instructor-only
// SOLUTION - Session 5: history screen widget tests, incl. D7 at UI level.

import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/data/api/seed_data.dart';
import 'package:banking_lab/domain/models/bank_transaction.dart';
import 'package:banking_lab/features/history/history_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_data.dart';

void main() {
  late MockTransactionRepository repository;
  final transactions = [
    testTransaction(id: 's', status: TransactionStatus.success),
    testTransaction(id: 'p', status: TransactionStatus.pending),
    testTransaction(id: 'f', status: TransactionStatus.failed),
  ];

  setUp(() => repository = MockTransactionRepository());

  Future<void> pump(WidgetTester tester) =>
      pumpScreen(tester, HistoryScreen(accounts: SeedData.accounts()), transactions: repository);

  testWidgets('lists every transaction with its status', (tester) async {
    when(() => repository.fetchTransactions()).thenAnswer((_) async => transactions);
    await pump(tester);

    expect(find.byKey(AppKeys.historyItem('s')), findsOneWidget);
    expect(find.byKey(AppKeys.historyItem('p')), findsOneWidget);
    expect(find.byKey(AppKeys.historyItem('f')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(AppKeys.historyItemStatus('p'))).data, 'Pending');
  });

  testWidgets('the Pending filter shows only pending transactions', (tester) async {
    when(() => repository.fetchTransactions()).thenAnswer((_) async => transactions);
    await pump(tester);

    await tester.tap(find.byKey(AppKeys.historyFilter('pending')));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.historyItem('p')), findsOneWidget);
    expect(find.byKey(AppKeys.historyItem('s')), findsNothing);
    expect(find.byKey(AppKeys.historyItem('f')), findsNothing);
  });

  testWidgets('a filter with no matches shows the empty state', (tester) async {
    when(() => repository.fetchTransactions())
        .thenAnswer((_) async => [testTransaction(id: 's', status: TransactionStatus.success)]);
    await pump(tester);

    // The chip row scrolls horizontally: bring the chip on screen first.
    await tester.ensureVisible(find.byKey(AppKeys.historyFilter('failed')));
    await tester.tap(find.byKey(AppKeys.historyFilter('failed')));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.historyEmpty), findsOneWidget);
  });

  testWidgets('tapping a transaction opens its details', (tester) async {
    when(() => repository.fetchTransactions()).thenAnswer((_) async => transactions);
    await pump(tester);

    await tester.tap(find.byKey(AppKeys.historyItem('f')));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.transactionDetails), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(AppKeys.transactionDetailsStatus)).data, 'Failed');
  });

  testWidgets('D7 regression: a failed load shows the error, not a spinner', (tester) async {
    when(() => repository.fetchTransactions()).thenThrow(const NetworkException());
    await pump(tester);

    expect(find.byKey(AppKeys.historyError), findsOneWidget);
    expect(find.byKey(AppKeys.historyLoading), findsNothing);
  });
}
