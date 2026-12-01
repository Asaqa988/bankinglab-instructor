// @instructor-only
// SOLUTION - Session 5: widget tests for the transfer screen,
// incl. D2 (zero amount), D4 (double tap) and D8 (timeout) at UI level.

import 'dart:async';

import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/data/api/seed_data.dart';
import 'package:banking_lab/domain/models/bank_transaction.dart';
import 'package:banking_lab/domain/models/transfer.dart';
import 'package:banking_lab/features/transfers/transfer_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_data.dart';

void main() {
  late MockTransferRepository repository;

  setUpAll(registerFallbacks);
  setUp(() => repository = MockTransferRepository());

  Future<void> pump(WidgetTester tester) =>
      pumpScreen(tester, TransferScreen(accounts: SeedData.accounts()), transfers: repository);

  /// Fills an own-account transfer Current JOD -> Savings JOD.
  Future<void> fillOwnTransfer(WidgetTester tester, String amount) async {
    await tester.tap(find.byKey(AppKeys.transferDestinationDropdown));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('transfer.destination.acc-savings-jod')).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(AppKeys.transferAmountField), amount);
    await tester.tap(find.byKey(AppKeys.transferContinueButton));
    await tester.pumpAndSettle();
  }

  testWidgets('D2 regression: amount 0 shows an error and stays on the form', (tester) async {
    await pump(tester);

    await fillOwnTransfer(tester, '0');

    expect(find.text('Enter an amount greater than zero.'), findsOneWidget);
    expect(find.byKey(AppKeys.transferReview), findsNothing);
  });

  testWidgets('amount above available balance shows insufficient funds', (tester) async {
    await pump(tester);

    await fillOwnTransfer(tester, '2450.001');

    expect(find.text('Insufficient available balance.'), findsOneWidget);
  });

  testWidgets('valid amount shows the review step', (tester) async {
    await pump(tester);

    await fillOwnTransfer(tester, '100');

    expect(find.byKey(AppKeys.transferReview), findsOneWidget);
    expect(find.text('JOD 100.000'), findsOneWidget);
  });

  testWidgets('CliQ: malformed recipient shows an error without calling the server', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(AppKeys.transferTypeCliq));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(AppKeys.transferRecipientField), '12');
    await tester.enterText(find.byKey(AppKeys.transferAmountField), '10');
    await tester.tap(find.byKey(AppKeys.transferContinueButton));
    await tester.pumpAndSettle();

    expect(find.text('Recipient not found. Check the mobile number or alias.'), findsOneWidget);
    verifyNever(() => repository.lookupRecipient(any()));
  });

  testWidgets('D4 regression: a double tap on Confirm submits once', (tester) async {
    final pending = Completer<BankTransaction>();
    when(() => repository.submitTransfer(any())).thenAnswer((_) => pending.future);
    await pump(tester);
    await fillOwnTransfer(tester, '100');

    // Two taps before the UI has a chance to rebuild.
    await tester.tap(find.byKey(AppKeys.transferConfirmButton));
    await tester.tap(find.byKey(AppKeys.transferConfirmButton), warnIfMissed: false);
    pending.complete(testTransaction(type: TransactionType.ownTransfer));
    await tester.pumpAndSettle();

    verify(() => repository.submitTransfer(any())).called(1);
    expect(find.byKey(AppKeys.transferReceipt), findsOneWidget);
  });

  testWidgets('D8 regression: timeout shows "status unknown", not "failed"', (tester) async {
    when(() => repository.submitTransfer(any())).thenThrow(const ApiTimeoutException());
    await pump(tester);
    await fillOwnTransfer(tester, '100');

    await tester.tap(find.byKey(AppKeys.transferConfirmButton));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.transferUnknown), findsOneWidget);
    expect(find.byKey(AppKeys.transferFailure), findsNothing);
  });

  testWidgets('"Check status" after a timeout resends the same request', (tester) async {
    var calls = 0;
    when(() => repository.submitTransfer(any())).thenAnswer((_) async {
      if (calls++ == 0) throw const ApiTimeoutException();
      return testTransaction(type: TransactionType.ownTransfer);
    });
    await pump(tester);
    await fillOwnTransfer(tester, '100');
    await tester.tap(find.byKey(AppKeys.transferConfirmButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppKeys.transferCheckStatusButton));
    await tester.pumpAndSettle();

    final keys = verify(() => repository.submitTransfer(captureAny()))
        .captured
        .cast<TransferRequest>()
        .map((r) => r.idempotencyKey)
        .toSet();
    expect(keys, hasLength(1));
    expect(find.byKey(AppKeys.transferReceipt), findsOneWidget);
  });
}
