// Smoke tests for the whole app with the simulated backend and no delays.
// They prove the app starts, signs in and renders in both languages.
// Deeper behaviour is covered by the tests YOU write in each session.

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

  testWidgets('login + OTP shows the accounts dashboard', (tester) async {
    await pumpApp(tester);

    await tester.enterText(find.byKey(AppKeys.loginUsernameField), 'demo');
    await tester.enterText(find.byKey(AppKeys.loginPasswordField), 'demo123');
    await tester.tap(find.byKey(AppKeys.loginSubmitButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(AppKeys.otpField), '123456');
    await tester.tap(find.byKey(AppKeys.otpSubmitButton));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.accountCard('acc-current-jod')), findsOneWidget);
  });

  testWidgets('Arabic locale renders right-to-left', (tester) async {
    await pumpApp(tester, settings: const SettingsState(locale: Locale('ar')));

    final direction = Directionality.of(tester.element(find.byKey(AppKeys.loginSubmitButton)));
    expect(direction, TextDirection.rtl);
  });
}
