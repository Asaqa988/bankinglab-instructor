// @instructor-only
// SOLUTION - Session 5: widget tests for the Open Sub-Account screen,
// incl. the D6 regression and dialog handling.

import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/data/api/seed_data.dart';
import 'package:banking_lab/domain/models/account.dart';
import 'package:banking_lab/features/open_account/open_account_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_data.dart';

void main() {
  late MockAccountRepository repository;
  final existing = SeedData.accounts(); // Current JOD, Savings JOD, Current USD

  setUpAll(registerFallbacks);
  setUp(() => repository = MockAccountRepository());

  Future<void> pump(WidgetTester tester) =>
      pumpScreen(tester, OpenAccountScreen(existing: existing), accounts: repository);

  Future<void> choose(WidgetTester tester, AccountType type, Currency currency) async {
    await tester.tap(find.byKey(AppKeys.openAccountType(type.name)));
    await tester.tap(find.byKey(AppKeys.openAccountCurrency(currency.name)));
    await tester.pump();
    await tester.tap(find.byKey(AppKeys.openAccountContinueButton));
    await tester.pumpAndSettle();
  }

  testWidgets('Continue without a selection shows a validation message', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(AppKeys.openAccountContinueButton));
    await tester.pump();

    expect(find.byKey(AppKeys.openAccountError), findsOneWidget);
    expect(find.text('Select an account type and a currency.'), findsOneWidget);
  });

  testWidgets('D6 regression: duplicate Current JOD shows an error and no dialog', (tester) async {
    await pump(tester);

    await choose(tester, AccountType.current, Currency.jod);

    expect(find.byKey(AppKeys.openAccountError), findsOneWidget);
    expect(find.byKey(AppKeys.openAccountConfirmDialog), findsNothing);
    verifyNever(() => repository.openAccount(type: any(named: 'type'), currency: any(named: 'currency')));
  });

  testWidgets('Savings USD: confirm dialog -> account opened', (tester) async {
    final created = testAccount(id: 'acc-new', type: AccountType.savings, currency: Currency.usd, balance: '0');
    when(() => repository.openAccount(type: AccountType.savings, currency: Currency.usd))
        .thenAnswer((_) async => created);
    await pump(tester);

    await choose(tester, AccountType.savings, Currency.usd);
    expect(find.byKey(AppKeys.openAccountConfirmDialog), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.openAccountConfirmButton));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.openAccountSuccess), findsOneWidget);
    expect(find.byKey(AppKeys.accountCard('acc-new')), findsOneWidget);
    verify(() => repository.openAccount(type: AccountType.savings, currency: Currency.usd)).called(1);
  });

  testWidgets('Cancel in the dialog does not open an account', (tester) async {
    await pump(tester);

    await choose(tester, AccountType.savings, Currency.usd);
    await tester.tap(find.byKey(AppKeys.openAccountCancelButton));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.openAccountConfirmDialog), findsNothing);
    expect(find.byKey(AppKeys.openAccountContinueButton), findsOneWidget);
    verifyNever(() => repository.openAccount(type: any(named: 'type'), currency: any(named: 'currency')));
  });
}
