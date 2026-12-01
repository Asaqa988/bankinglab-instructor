// Session 5 exercise (part A): widget tests for the Open Sub-Account screen.
//
// Requirements: BR-SA-01 .. BR-SA-04
//
// Useful calls:
//   await tester.tap(find.byKey(AppKeys.openAccountType('savings')));
//   await tester.tap(find.byKey(AppKeys.openAccountCurrency('usd')));
//   await tester.pump();            // one frame
//   await tester.pumpAndSettle();   // until animations (e.g. dialogs) finish
//   expect(find.byKey(AppKeys.openAccountConfirmDialog), findsOneWidget);

import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/data/api/seed_data.dart';
import 'package:banking_lab/features/open_account/open_account_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';

void main() {
  late MockAccountRepository repository;
  final existing = SeedData.accounts(); // Current JOD, Savings JOD, Current USD

  setUpAll(registerFallbacks);
  setUp(() => repository = MockAccountRepository());

  Future<void> pump(WidgetTester tester) =>
      pumpScreen(tester, OpenAccountScreen(existing: existing), accounts: repository);

  // Example - already complete.
  testWidgets('Continue without a selection shows a validation message', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(AppKeys.openAccountContinueButton));
    await tester.pump();

    expect(find.byKey(AppKeys.openAccountError), findsOneWidget);
  });

  testWidgets('Savings + USD opens the confirmation dialog', (tester) async {
    // TODO
  }, skip: true);

  testWidgets('Confirm in the dialog opens the account and shows success', (tester) async {
    // TODO: stub repository.openAccount(...) first
  }, skip: true);

  testWidgets('Cancel in the dialog does not call the repository', (tester) async {
    // TODO: use verifyNever
  }, skip: true);

  testWidgets('Current + JOD (already owned) is rejected (BR-SA-03)', (tester) async {
    // TODO: what should the user see? Should the dialog appear?
  }, skip: true);
}
