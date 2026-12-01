import 'package:banking_lab/app.dart';
import 'package:banking_lab/core/di/app_dependencies.dart';
import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/data/api/scenario_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Starts the real app with the simulated backend.
///
/// A short latency keeps the journey realistic (loading states really
/// appear) while staying fast.
Future<AppDependencies> launchApp(WidgetTester tester) async {
  final deps = AppDependencies.create(
    scenario: ScenarioController(
      latency: const Duration(milliseconds: 150),
      slowLatency: const Duration(milliseconds: 600),
      timeoutAfter: const Duration(milliseconds: 300),
    ),
  );
  await tester.pumpWidget(BankingLabApp(dependencies: deps));
  await tester.pumpAndSettle();
  return deps;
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

/// Taps a widget after scrolling it into view.
///
/// On a real window the screen is small and a `ListView` only BUILDS the
/// items that are visible. `ensureVisible` needs the widget to exist, so we
/// scroll the vertical list until it is built instead.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Selects an item of an open-able dropdown by its item key.
Future<void> selectDropdownItem(WidgetTester tester, Key dropdown, String itemKey) async {
  await tapVisible(tester, find.byKey(dropdown));
  await tester.tap(find.byKey(Key(itemKey)).last);
  await tester.pumpAndSettle();
}

String availableBalanceOf(WidgetTester tester, String accountId) =>
    tester.widget<Text>(find.byKey(AppKeys.accountAvailableBalance(accountId))).data!;
