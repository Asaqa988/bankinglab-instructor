// @instructor-only
// Reference tests for the remaining TransferCubit behaviour:
// source selection, CliQ lookup errors, edit, and field-error mapping.

import 'package:banking_lab/core/errors/error_kind.dart';
import 'package:banking_lab/core/money/money.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/data/api/seed_data.dart';
import 'package:banking_lab/domain/models/account.dart';
import 'package:banking_lab/domain/models/transfer.dart';
import 'package:banking_lab/domain/rules/transfer_rules.dart';
import 'package:banking_lab/features/transfers/transfer_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';

/// Rules that always report a fixed failure, to test how the cubit maps
/// each failure to a form field.
class _FixedRules extends TransferRules {
  const _FixedRules(this.failure);
  final TransferFailure failure;

  @override
  TransferFailure? validateOwnTransfer({
    required Account source,
    required Account? destination,
    required Money amount,
  }) =>
      failure;
}

void main() {
  late MockTransferRepository repository;
  final accounts = SeedData.accounts();
  final currentJod = accounts[0];
  final savingsJod = accounts[1];

  setUpAll(registerFallbacks);
  setUp(() => repository = MockTransferRepository());

  TransferCubit buildCubit({TransferRules rules = const TransferRules()}) {
    var counter = 0;
    return TransferCubit(
      repository: repository,
      accounts: accounts,
      rules: rules,
      idGenerator: () => 'key-${++counter}',
    );
  }

  blocTest<TransferCubit, TransferState>(
    'selectSource changes the source and clears amount/destination errors',
    build: buildCubit,
    seed: () => TransferState(
      accounts: accounts,
      source: currentJod,
      amountError: TransferFailure.insufficientFunds,
      destinationError: TransferFailure.sameAccount,
    ),
    act: (cubit) => cubit.selectSource(savingsJod),
    verify: (cubit) {
      expect(cubit.state.source, savingsJod);
      expect(cubit.state.amountError, isNull);
      expect(cubit.state.destinationError, isNull);
    },
  );

  blocTest<TransferCubit, TransferState>(
    'CliQ: amount above the balance is reported before any lookup',
    build: buildCubit,
    act: (cubit) async {
      cubit
        ..changeType(TransferType.cliq)
        ..recipientChanged('AHMAD')
        ..amountChanged('2450.001');
      await cubit.review();
    },
    verify: (cubit) {
      expect(cubit.state.amountError, TransferFailure.insufficientFunds);
      verifyNever(() => repository.lookupRecipient(any()));
    },
  );

  blocTest<TransferCubit, TransferState>(
    'CliQ: unknown recipient from the server is shown on the recipient field',
    setUp: () => when(() => repository.lookupRecipient(any()))
        .thenThrow(const TransferRejectedException(TransferFailure.invalidRecipient)),
    build: buildCubit,
    act: (cubit) async {
      cubit
        ..changeType(TransferType.cliq)
        ..recipientChanged('NOBODY')
        ..amountChanged('10');
      await cubit.review();
    },
    verify: (cubit) {
      expect(cubit.state.step, TransferStep.form);
      expect(cubit.state.recipientError, TransferFailure.invalidRecipient);
    },
  );

  blocTest<TransferCubit, TransferState>(
    'CliQ: a network error during lookup returns to the form with the error',
    setUp: () => when(() => repository.lookupRecipient(any())).thenThrow(const NetworkException()),
    build: buildCubit,
    act: (cubit) async {
      cubit
        ..changeType(TransferType.cliq)
        ..recipientChanged('AHMAD')
        ..amountChanged('10');
      await cubit.review();
    },
    expect: () => [
      isA<TransferState>(), // changeType
      isA<TransferState>(), // recipientChanged
      isA<TransferState>(), // amountChanged
      isA<TransferState>().having((s) => s.step, 'step', TransferStep.lookingUp),
      isA<TransferState>()
          .having((s) => s.step, 'step', TransferStep.form)
          .having((s) => s.error, 'error', ErrorKind.network),
    ],
  );

  blocTest<TransferCubit, TransferState>(
    'edit returns to the form and clears the previous outcome',
    build: buildCubit,
    seed: () => TransferState(
      accounts: accounts,
      source: currentJod,
      step: TransferStep.failure,
      rejection: TransferFailure.dailyLimitExceeded,
      error: ErrorKind.rejected,
    ),
    act: (cubit) => cubit.edit(),
    verify: (cubit) {
      expect(cubit.state.step, TransferStep.form);
      expect(cubit.state.rejection, isNull);
      expect(cubit.state.error, isNull);
    },
  );

  blocTest<TransferCubit, TransferState>(
    'review is ignored while a lookup is in progress',
    build: buildCubit,
    seed: () => TransferState(accounts: accounts, source: currentJod, step: TransferStep.lookingUp),
    act: (cubit) => cubit.review(),
    expect: () => const <TransferState>[],
  );

  group('field error mapping', () {
    for (final (failure, field) in [
      (TransferFailure.sameAccount, 'destination'),
      (TransferFailure.accountNotFound, 'destination'),
      (TransferFailure.invalidRecipient, 'recipient'),
      (TransferFailure.dailyLimitExceeded, 'amount'),
    ]) {
      blocTest<TransferCubit, TransferState>(
        '${failure.name} is shown on the $field field',
        build: () => buildCubit(rules: _FixedRules(failure)),
        act: (cubit) async {
          cubit
            ..selectDestination(savingsJod)
            ..amountChanged('10');
          await cubit.review();
        },
        verify: (cubit) {
          final shown = switch (field) {
            'destination' => cubit.state.destinationError,
            'recipient' => cubit.state.recipientError,
            _ => cubit.state.amountError,
          };
          expect(shown, failure);
        },
      );
    }
  });
}
