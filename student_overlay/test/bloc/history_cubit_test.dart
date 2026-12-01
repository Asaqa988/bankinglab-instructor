// Session 4 exercise (part B): HistoryCubit
//
// Requirements: BR-TH-01 .. BR-TH-05

import 'package:banking_lab/domain/models/bank_transaction.dart';
import 'package:banking_lab/features/history/history_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/test_data.dart';

void main() {
  late MockTransactionRepository repository;
  final all = [
    testTransaction(id: 's', status: TransactionStatus.success),
    testTransaction(id: 'p', status: TransactionStatus.pending),
    testTransaction(id: 'f', status: TransactionStatus.failed),
  ];

  setUp(() => repository = MockTransactionRepository());

  // Example - already complete.
  blocTest<HistoryCubit, HistoryState>(
    'load: [loading, loaded]',
    setUp: () => when(() => repository.fetchTransactions()).thenAnswer((_) async => all),
    build: () => HistoryCubit(repository),
    act: (cubit) => cubit.load(),
    expect: () => [
      const HistoryState(isLoading: true),
      HistoryState(transactions: all),
    ],
  );

  // TODO 1: load fails with NetworkException. Which two states should be
  //         emitted? (BR-TH-05: what must happen to the loading indicator?)

  // TODO 2: setFilter(TransactionStatus.pending) -> state.visible contains only 'p'

  // TODO 3: setFilter(null) after a filter -> all transactions visible again
}
