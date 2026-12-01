// @instructor-only
// SOLUTION - Session 4: OpenAccountCubit, incl. the D6 regression.

import 'package:banking_lab/core/errors/error_kind.dart';
import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/data/api/seed_data.dart';
import 'package:banking_lab/domain/models/account.dart';
import 'package:banking_lab/domain/rules/sub_account_rules.dart';
import 'package:banking_lab/features/open_account/open_account_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/test_data.dart';

void main() {
  late MockAccountRepository repository;
  final existing = SeedData.accounts(); // Current JOD, Savings JOD, Current USD
  final created = testAccount(id: 'new', type: AccountType.savings, currency: Currency.usd, balance: '0');

  setUpAll(registerFallbacks);
  setUp(() => repository = MockAccountRepository());

  OpenAccountCubit buildCubit() => OpenAccountCubit(repository: repository, existing: existing);

  blocTest<OpenAccountCubit, OpenAccountState>(
    'review without a selection flags selectionMissing',
    build: buildCubit,
    act: (cubit) => cubit.review(),
    verify: (cubit) {
      expect(cubit.state.selectionMissing, isTrue);
      expect(cubit.state.step, OpenAccountStep.form);
    },
  );

  blocTest<OpenAccountCubit, OpenAccountState>(
    'D6 regression: Current JOD already exists -> duplicateAccount, no review',
    build: buildCubit,
    act: (cubit) => cubit
      ..selectType(AccountType.current)
      ..selectCurrency(Currency.jod)
      ..review(),
    verify: (cubit) {
      expect(cubit.state.rejection, OpenAccountFailure.duplicateAccount);
      expect(cubit.state.step, OpenAccountStep.form);
    },
  );

  blocTest<OpenAccountCubit, OpenAccountState>(
    'Savings USD is allowed -> review',
    build: buildCubit,
    act: (cubit) => cubit
      ..selectType(AccountType.savings)
      ..selectCurrency(Currency.usd)
      ..review(),
    verify: (cubit) => expect(cubit.state.step, OpenAccountStep.review),
  );

  blocTest<OpenAccountCubit, OpenAccountState>(
    'not eligible without a funded account',
    build: () => OpenAccountCubit(
      repository: repository,
      existing: [testAccount(balance: '0')],
    ),
    act: (cubit) => cubit
      ..selectType(AccountType.savings)
      ..selectCurrency(Currency.usd)
      ..review(),
    verify: (cubit) => expect(cubit.state.rejection, OpenAccountFailure.notEligible),
  );

  blocTest<OpenAccountCubit, OpenAccountState>(
    'submit: [submitting, success(created)]',
    setUp: () => when(() => repository.openAccount(type: AccountType.savings, currency: Currency.usd))
        .thenAnswer((_) async => created),
    build: buildCubit,
    seed: () => OpenAccountState(
      existing: existing,
      type: AccountType.savings,
      currency: Currency.usd,
      step: OpenAccountStep.review,
    ),
    act: (cubit) => cubit.submit(),
    expect: () => [
      isA<OpenAccountState>().having((s) => s.step, 'step', OpenAccountStep.submitting),
      isA<OpenAccountState>()
          .having((s) => s.step, 'step', OpenAccountStep.success)
          .having((s) => s.created, 'created', created),
    ],
  );

  blocTest<OpenAccountCubit, OpenAccountState>(
    'submit: backend duplicate rejection returns to the form with the message',
    setUp: () => when(() => repository.openAccount(type: any(named: 'type'), currency: any(named: 'currency')))
        .thenThrow(const AccountRejectedException(OpenAccountFailure.duplicateAccount)),
    build: buildCubit,
    seed: () => OpenAccountState(
      existing: existing,
      type: AccountType.savings,
      currency: Currency.usd,
      step: OpenAccountStep.review,
    ),
    act: (cubit) => cubit.submit(),
    verify: (cubit) {
      expect(cubit.state.step, OpenAccountStep.form);
      expect(cubit.state.rejection, OpenAccountFailure.duplicateAccount);
    },
  );

  blocTest<OpenAccountCubit, OpenAccountState>(
    'submit: network error -> failure step',
    setUp: () => when(() => repository.openAccount(type: any(named: 'type'), currency: any(named: 'currency')))
        .thenThrow(const NetworkException()),
    build: buildCubit,
    seed: () => OpenAccountState(
      existing: existing,
      type: AccountType.savings,
      currency: Currency.usd,
      step: OpenAccountStep.review,
    ),
    act: (cubit) => cubit.submit(),
    verify: (cubit) {
      expect(cubit.state.step, OpenAccountStep.failure);
      expect(cubit.state.error, ErrorKind.network);
    },
  );
}
