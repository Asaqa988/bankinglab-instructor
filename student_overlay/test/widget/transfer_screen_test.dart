// Session 5 exercise (part B): widget tests for the transfer screen.
//
// Requirements: BR-TR-01 .. BR-TR-11

import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/data/api/seed_data.dart';
import 'package:banking_lab/features/transfers/transfer_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';

void main() {
  late MockTransferRepository repository;

  setUpAll(registerFallbacks);
  setUp(() => repository = MockTransferRepository());

  Future<void> pump(WidgetTester tester) =>
      pumpScreen(tester, TransferScreen(accounts: SeedData.accounts()), transfers: repository);

  /// Fills an own-account transfer Current JOD -> Savings JOD and taps Continue.
  Future<void> fillOwnTransfer(WidgetTester tester, String amount) async {
    await tester.tap(find.byKey(AppKeys.transferDestinationDropdown));
    await tester.pumpAndSettle();
    // The dropdown shows each item twice while open: use .last
    await tester.tap(find.byKey(const Key('transfer.destination.acc-savings-jod')).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(AppKeys.transferAmountField), amount);
    await tester.tap(find.byKey(AppKeys.transferContinueButton));
    await tester.pumpAndSettle();
  }

  // Example - already complete.
  testWidgets('a valid amount shows the review step', (tester) async {
    await pump(tester);

    await fillOwnTransfer(tester, '100');

    expect(find.byKey(AppKeys.transferReview), findsOneWidget);
  });

  testWidgets('amount 0 shows an error and stays on the form (BR-TR-01)', (tester) async {
    // TODO
  }, skip: true);

  testWidgets('CliQ: malformed recipient "12" shows an error (BR-TR-05)', (tester) async {
    // TODO: tap AppKeys.transferTypeCliq first
  }, skip: true);

  testWidgets('a double tap on Confirm submits once (BR-TR-10)', (tester) async {
    // TODO: make submitTransfer return a Completer's future so it stays
    //       "in flight", tap twice, then complete it.
  }, skip: true);

  testWidgets('a timeout does not show "Transfer not completed" (BR-TR-11)', (tester) async {
    // TODO
  }, skip: true);
}
