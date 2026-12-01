// Session 4 live-coding example: testing a Cubit with bloc_test + Mocktail.
//
// bloc_test checks the exact SEQUENCE of states a cubit emits.

import 'package:banking_lab/core/errors/error_kind.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/features/accounts/accounts_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/test_data.dart';

void main() {
  late MockAccountRepository repository;
  final accounts = [testAccount(id: 'a'), testAccount(id: 'b')];

  setUp(() => repository = MockAccountRepository());

  test('initial state is AccountsStatus.initial', () {
    expect(AccountsCubit(repository).state.status, AccountsStatus.initial);
  });

  blocTest<AccountsCubit, AccountsState>(
    'emits [loading, success] when accounts load',
    setUp: () => when(() => repository.fetchAccounts()).thenAnswer((_) async => accounts),
    build: () => AccountsCubit(repository),
    act: (cubit) => cubit.load(),
    expect: () => [
      const AccountsState(status: AccountsStatus.loading),
      AccountsState(status: AccountsStatus.success, accounts: accounts),
    ],
  );

  blocTest<AccountsCubit, AccountsState>(
    'emits [loading, empty] when there are no accounts',
    setUp: () => when(() => repository.fetchAccounts()).thenAnswer((_) async => []),
    build: () => AccountsCubit(repository),
    act: (cubit) => cubit.load(),
    expect: () => const [
      AccountsState(status: AccountsStatus.loading),
      AccountsState(status: AccountsStatus.empty),
    ],
  );

  blocTest<AccountsCubit, AccountsState>(
    'emits [loading, failure(network)] when the network fails',
    setUp: () => when(() => repository.fetchAccounts()).thenThrow(const NetworkException()),
    build: () => AccountsCubit(repository),
    act: (cubit) => cubit.load(),
    expect: () => const [
      AccountsState(status: AccountsStatus.loading),
      AccountsState(status: AccountsStatus.failure, error: ErrorKind.network),
    ],
    verify: (_) => verify(() => repository.fetchAccounts()).called(1),
  );
}
