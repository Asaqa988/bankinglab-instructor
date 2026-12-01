// Session 4 exercise: testing the transfer workflow states with bloc_test.
//
// Requirements: BR-TR-08 .. BR-TR-11 (docs/BUSINESS_REQUIREMENTS.md)
//
// blocTest<Cubit, State>(
//   'description',
//   setUp:  () => when(...)...,     // stub the mock repository
//   build:  () => cubit,
//   seed:   () => someState,        // optional: start from a given state
//   act:    (cubit) => cubit.doSomething(),
//   expect: () => [state1, state2], // exact sequence of emitted states
//   verify: (cubit) { ... },        // extra checks after act
// );

import 'package:banking_lab/data/api/seed_data.dart';
import 'package:banking_lab/domain/models/bank_transaction.dart';
import 'package:banking_lab/features/transfers/transfer_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/test_data.dart';

void main() {
  late MockTransferRepository repository;
  final accounts = SeedData.accounts();
  final currentJod = accounts[0];
  final savingsJod = accounts[1];
  final receipt = testTransaction(id: 'tx-1', type: TransactionType.ownTransfer);

  setUpAll(registerFallbacks);
  setUp(() => repository = MockTransferRepository());

  /// Like the real app, every new id is different: key-1, key-2, ...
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

  // Example - already complete.
  blocTest<TransferCubit, TransferState>(
    'success: [submitting, success]',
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

  // TODO 1: business rejection (TransferRejectedException) -> [submitting, failure]
  //         and state.rejection holds the TransferFailure.

  // TODO 2: NetworkException -> [submitting, failure] with error ErrorKind.network

  // TODO 3: ApiTimeoutException. Read BR-TR-11 carefully: what should the
  //         final step be? Write the test from the requirement, not the code.

  // TODO 4: double tap. Call confirm() twice without awaiting the first,
  //         then verify submitTransfer was called exactly once (BR-TR-10).

  // TODO 5: retry after a NetworkException. Capture both requests with
  //         verify(() => repository.submitTransfer(captureAny())).captured
  //         and check the idempotency keys (BR-TR-10).
}
