// @instructor-only
// SOLUTION - Session 6 exercise (part C).
//   flutter test integration_test/cliq_journey_test.dart -d windows

import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/data/api/scenario_controller.dart';
import 'package:banking_lab/features/history/history_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pending CliQ transfer appears under the Pending filter', (tester) async {
    final deps = await launchApp(tester);
    await signIn(tester);
    deps.scenario.scenario = ApiScenario.pendingTransfers;

    await tapVisible(tester, find.byKey(AppKeys.dashboardTransferButton));
    await tester.tap(find.byKey(AppKeys.transferTypeCliq));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(AppKeys.transferRecipientField), 'SARA22');
    await tester.enterText(find.byKey(AppKeys.transferAmountField), '20');
    await tester.tap(find.byKey(AppKeys.transferContinueButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.transferConfirmButton));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(AppKeys.transferReceiptStatus)).data, 'Pending');
    await tester.tap(find.byKey(AppKeys.transferDoneButton));
    await tester.pumpAndSettle();
    expect(availableBalanceOf(tester, 'acc-current-jod'), 'JOD 2,430.000');

    await tapVisible(tester, find.byKey(AppKeys.dashboardHistoryButton));
    await tester.tap(find.byKey(AppKeys.historyFilter('pending')));
    await tester.pumpAndSettle();

    expect(find.byType(TransactionTile), findsOneWidget);
    expect(find.text('-JOD 20.000'), findsOneWidget);
  });
}
