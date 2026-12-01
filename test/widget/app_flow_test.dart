// @instructor-only
// Full-app smoke tests (reference). Students get a smaller version from
// student_overlay/ so their coverage comes from their own tests.

import 'package:banking_lab/app.dart';
import 'package:banking_lab/core/di/app_dependencies.dart';
import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/data/api/scenario_controller.dart';
import 'package:banking_lab/features/settings/settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDependencies deps;

  setUp(() {
    deps = AppDependencies.create(scenario: ScenarioController.instant());
  });

  Future<void> pumpApp(WidgetTester tester, {SettingsState? settings}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(BankingLabApp(dependencies: deps, initialSettings: settings));
    await tester.pumpAndSettle();
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.enterText(find.byKey(AppKeys.loginUsernameField), 'demo');
    await tester.enterText(find.byKey(AppKeys.loginPasswordField), 'demo123');
    await tester.tap(find.byKey(AppKeys.loginSubmitButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(AppKeys.otpField), '123456');
    await tester.tap(find.byKey(AppKeys.otpSubmitButton));
    await tester.pumpAndSettle();
  }

  testWidgets('shows an error for invalid credentials', (tester) async {
    await pumpApp(tester);
    await tester.enterText(find.byKey(AppKeys.loginUsernameField), 'demo');
    await tester.enterText(find.byKey(AppKeys.loginPasswordField), 'wrong');
    await tester.tap(find.byKey(AppKeys.loginSubmitButton));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.loginErrorText), findsOneWidget);
    expect(find.byKey(AppKeys.otpField), findsNothing);
  });

  testWidgets('login + OTP shows the accounts dashboard', (tester) async {
    await pumpApp(tester);
    await signIn(tester);

    expect(find.byKey(AppKeys.accountCard('acc-current-jod')), findsOneWidget);
    expect(find.byKey(AppKeys.accountCard('acc-current-usd')), findsOneWidget);
    final balance = tester.widget<Text>(find.byKey(AppKeys.accountAvailableBalance('acc-current-jod')));
    expect(balance.data, 'JOD 2,450.000');
  });

  testWidgets('dashboard shows the empty state', (tester) async {
    deps.scenario.scenario = ApiScenario.emptyAccounts;
    await pumpApp(tester);
    await signIn(tester);

    expect(find.byKey(AppKeys.dashboardEmpty), findsOneWidget);
  });

  testWidgets('CliQ transfer: form -> review -> receipt', (tester) async {
    await pumpApp(tester);
    await signIn(tester);

    await tester.tap(find.byKey(AppKeys.dashboardTransferButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.transferTypeCliq));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(AppKeys.transferRecipientField), 'ahmad');
    await tester.enterText(find.byKey(AppKeys.transferAmountField), '25');
    await tester.tap(find.byKey(AppKeys.transferContinueButton));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.transferReview), findsOneWidget);
    expect(find.text('Ahmad Saleh (AHMAD)'), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.transferConfirmButton));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.transferReceipt), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(AppKeys.transferReceiptStatus)).data, 'Successful');

    await tester.tap(find.byKey(AppKeys.transferDoneButton));
    await tester.pumpAndSettle();
    final balance = tester.widget<Text>(find.byKey(AppKeys.accountAvailableBalance('acc-current-jod')));
    expect(balance.data, 'JOD 2,425.000');
  });

  testWidgets('session expiry on the dashboard returns to login', (tester) async {
    await pumpApp(tester);
    await signIn(tester);

    deps.scenario.scenario = ApiScenario.unauthorized;
    await tester.drag(find.byKey(AppKeys.dashboardAccountList), const Offset(0, 400));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.loginSubmitButton), findsOneWidget);
    expect(find.byKey(AppKeys.loginErrorText), findsOneWidget);
  });

  testWidgets('open a Savings USD account from the dashboard', (tester) async {
    await pumpApp(tester);
    await signIn(tester);

    await tester.tap(find.byKey(AppKeys.dashboardOpenAccountButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openAccountType('savings')));
    await tester.tap(find.byKey(AppKeys.openAccountCurrency('usd')));
    await tester.pump();
    await tester.tap(find.byKey(AppKeys.openAccountContinueButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openAccountConfirmButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openAccountDoneButton));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.dashboardAccountList), findsOneWidget);
    expect(find.textContaining('USD 0.00'), findsOneWidget);
  });

  testWidgets('history shows the seeded transactions', (tester) async {
    await pumpApp(tester);
    await signIn(tester);

    await tester.tap(find.byKey(AppKeys.dashboardHistoryButton));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.historyItem('tx-seed-1')), findsOneWidget);
    expect(find.byKey(AppKeys.historyItem('tx-seed-3')), findsOneWidget);
  });

  testWidgets('Arabic locale renders right-to-left', (tester) async {
    await pumpApp(tester, settings: const SettingsState(locale: Locale('ar')));

    final direction = Directionality.of(tester.element(find.byKey(AppKeys.loginSubmitButton)));
    expect(direction, TextDirection.rtl);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });
}
