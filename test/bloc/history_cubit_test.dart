// @instructor-only
// SOLUTION - Session 4: HistoryCubit, incl. the D7 regression.

import 'package:banking_lab/core/errors/error_kind.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/domain/models/bank_transaction.dart';
import 'package:banking_lab/features/history/history_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/test_data.dart';

void main() {
  late MockTransactionRepository repository;
  final success = testTransaction(id: 's', status: TransactionStatus.success);
  final pending = testTransaction(id: 'p', status: TransactionStatus.pending);
  final failed = testTransaction(id: 'f', status: TransactionStatus.failed);
  final all = [success, pending, failed];

  setUp(() => repository = MockTransactionRepository());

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

  blocTest<HistoryCubit, HistoryState>(
    'D7 regression: failure clears the loading flag',
    setUp: () => when(() => repository.fetchTransactions()).thenThrow(const NetworkException()),
    build: () => HistoryCubit(repository),
    act: (cubit) => cubit.load(),
    expect: () => const [
      HistoryState(isLoading: true),
      HistoryState(isLoading: false, error: ErrorKind.network),
    ],
  );

  blocTest<HistoryCubit, HistoryState>(
    'D7 regression: retry after failure clears the error and loads',
    setUp: () {
      var calls = 0;
      when(() => repository.fetchTransactions()).thenAnswer((_) async {
        if (calls++ == 0) throw const ApiTimeoutException();
        return all;
      });
    },
    build: () => HistoryCubit(repository),
    act: (cubit) async {
      await cubit.load();
      await cubit.load();
    },
    verify: (cubit) {
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.error, isNull);
      expect(cubit.state.transactions, all);
    },
  );

  group('filter (BR-TH-03)', () {
    blocTest<HistoryCubit, HistoryState>(
      'pending filter shows only pending transactions',
      build: () => HistoryCubit(repository),
      seed: () => HistoryState(transactions: all),
      act: (cubit) => cubit.setFilter(TransactionStatus.pending),
      verify: (cubit) => expect(cubit.state.visible, [pending]),
    );

    blocTest<HistoryCubit, HistoryState>(
      'clearing the filter shows everything again',
      build: () => HistoryCubit(repository),
      seed: () => HistoryState(transactions: all, filter: TransactionStatus.failed),
      act: (cubit) => cubit.setFilter(null),
      verify: (cubit) => expect(cubit.state.visible, all),
    );
  });
}
