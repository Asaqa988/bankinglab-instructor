// @instructor-only
// SOLUTION - Session 4: transfer workflow states, incl. D4 and D8 regressions.

import 'package:banking_lab/core/errors/error_kind.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/data/api/seed_data.dart';
import 'package:banking_lab/domain/models/bank_transaction.dart';
import 'package:banking_lab/domain/models/transfer.dart';
import 'package:banking_lab/domain/rules/transfer_rules.dart';
import 'package:banking_lab/features/transfers/transfer_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/test_data.dart';

void main() {
  late MockTransferRepository repository;
  final accounts = SeedData.accounts();
  final currentJod = accounts[0]; // available 2,450.000
  final savingsJod = accounts[1];
  final receipt = testTransaction(id: 'tx-1', type: TransactionType.ownTransfer);

  setUpAll(registerFallbacks);
  setUp(() => repository = MockTransferRepository());

  /// Every call to the id generator returns a NEW id (key-1, key-2, ...),
  /// like the real one. A test that always returned 'key-1' could never
  /// detect a retry that wrongly creates a new key.
  TransferCubit buildCubit() {
    var counter = 0;
    return TransferCubit(
      repository: repository,
      accounts: accounts,
      idGenerator: () => 'key-${++counter}',
    );
  }

  /// A state that has passed review and is ready to confirm.
  TransferState reviewed() => TransferState(
        accounts: accounts,
        source: currentJod,
        destination: savingsJod,
        amountText: '100',
        amount: jod('100'),
        step: TransferStep.review,
        idempotencyKey: 'key-1',
      );

  group('review (form validation)', () {
    blocTest<TransferCubit, TransferState>(
      'valid own transfer moves to review with an idempotency key',
      build: buildCubit,
      act: (cubit) async {
        cubit
          ..selectDestination(savingsJod)
          ..amountChanged('100');
        await cubit.review();
      },
      verify: (cubit) {
        expect(cubit.state.step, TransferStep.review);
        expect(cubit.state.amount, jod('100'));
        expect(cubit.state.idempotencyKey, 'key-1');
      },
    );

    blocTest<TransferCubit, TransferState>(
      'non-numeric amount shows invalidAmount and stays on the form',
      build: buildCubit,
      act: (cubit) async {
        cubit
          ..selectDestination(savingsJod)
          ..amountChanged('abc');
        await cubit.review();
      },
      verify: (cubit) {
        expect(cubit.state.step, TransferStep.form);
        expect(cubit.state.amountError, TransferFailure.invalidAmount);
      },
    );

    blocTest<TransferCubit, TransferState>(
      'missing destination is reported on the destination field',
      build: buildCubit,
      act: (cubit) async {
        cubit.amountChanged('10');
        await cubit.review();
      },
      verify: (cubit) => expect(cubit.state.destinationError, TransferFailure.destinationRequired),
    );

    blocTest<TransferCubit, TransferState>(
      'CliQ: looks up the recipient, then shows review with the name',
      setUp: () => when(() => repository.lookupRecipient('AHMAD'))
          .thenAnswer((_) async => const CliqRecipient(identifier: 'AHMAD', name: 'Ahmad Saleh')),
      build: buildCubit,
      act: (cubit) async {
        cubit
          ..changeType(TransferType.cliq)
          ..recipientChanged('AHMAD')
          ..amountChanged('25');
        await cubit.review();
      },
      verify: (cubit) {
        expect(cubit.state.step, TransferStep.review);
        expect(cubit.state.recipient?.name, 'Ahmad Saleh');
      },
    );

    blocTest<TransferCubit, TransferState>(
      'CliQ: malformed recipient never calls the repository',
      build: buildCubit,
      act: (cubit) async {
        cubit
          ..changeType(TransferType.cliq)
          ..recipientChanged('12')
          ..amountChanged('25');
        await cubit.review();
      },
      verify: (cubit) {
        expect(cubit.state.recipientError, TransferFailure.invalidRecipient);
        verifyNever(() => repository.lookupRecipient(any()));
      },
    );
  });

  group('confirm (submission)', () {
    blocTest<TransferCubit, TransferState>(
      'success: [submitting, success(receipt)]',
      setUp: () => when(() => repository.submitTransfer(any())).thenAnswer((_) async => receipt),
      build: buildCubit,
      seed: reviewed,
      act: (cubit) => cubit.confirm(),
      expect: () => [
        isA<TransferState>().having((s) => s.step, 'step', TransferStep.submitting),
        isA<TransferState>()
            .having((s) => s.step, 'step', TransferStep.success)
            .having((s) => s.receipt, 'receipt', receipt),
      ],
    );

    blocTest<TransferCubit, TransferState>(
      'business rejection: [submitting, failure(rejection)]',
      setUp: () => when(() => repository.submitTransfer(any()))
          .thenThrow(const TransferRejectedException(TransferFailure.dailyLimitExceeded)),
      build: buildCubit,
      seed: reviewed,
      act: (cubit) => cubit.confirm(),
      expect: () => [
        isA<TransferState>().having((s) => s.step, 'step', TransferStep.submitting),
        isA<TransferState>()
            .having((s) => s.step, 'step', TransferStep.failure)
            .having((s) => s.rejection, 'rejection', TransferFailure.dailyLimitExceeded),
      ],
    );

    blocTest<TransferCubit, TransferState>(
      'network error: [submitting, failure(network)]',
      setUp: () => when(() => repository.submitTransfer(any())).thenThrow(const NetworkException()),
      build: buildCubit,
      seed: reviewed,
      act: (cubit) => cubit.confirm(),
      expect: () => [
        isA<TransferState>().having((s) => s.step, 'step', TransferStep.submitting),
        isA<TransferState>()
            .having((s) => s.step, 'step', TransferStep.failure)
            .having((s) => s.error, 'error', ErrorKind.network),
      ],
    );

    blocTest<TransferCubit, TransferState>(
      'D8 regression: timeout -> unknown (NOT failure)',
      setUp: () => when(() => repository.submitTransfer(any())).thenThrow(const ApiTimeoutException()),
      build: buildCubit,
      seed: reviewed,
      act: (cubit) => cubit.confirm(),
      expect: () => [
        isA<TransferState>().having((s) => s.step, 'step', TransferStep.submitting),
        isA<TransferState>().having((s) => s.step, 'step', TransferStep.unknown),
      ],
    );

    blocTest<TransferCubit, TransferState>(
      'D4 regression: confirming twice submits only once',
      setUp: () => when(() => repository.submitTransfer(any())).thenAnswer((_) async => receipt),
      build: buildCubit,
      seed: reviewed,
      act: (cubit) async {
        // Simulates a double tap: the second call arrives while the first
        // is still in flight.
        final first = cubit.confirm();
        final second = cubit.confirm();
        await Future.wait([first, second]);
      },
      verify: (_) => verify(() => repository.submitTransfer(any())).called(1),
    );

    blocTest<TransferCubit, TransferState>(
      'D4 regression: a retry reuses the SAME idempotency key',
      setUp: () {
        var calls = 0;
        when(() => repository.submitTransfer(any())).thenAnswer((_) async {
          if (calls++ == 0) throw const NetworkException();
          return receipt;
        });
      },
      build: buildCubit,
      seed: reviewed,
      act: (cubit) async {
        await cubit.confirm(); // fails
        await cubit.confirm(); // retry
      },
      verify: (cubit) {
        final requests = verify(() => repository.submitTransfer(captureAny())).captured;
        expect(requests, hasLength(2));
        expect(requests.cast<TransferRequest>().map((r) => r.idempotencyKey), everyElement('key-1'));
        expect(cubit.state.step, TransferStep.success);
      },
    );
  });
}
