// @instructor-only
// SOLUTION / DEMO - Sessions 6-7: the "double debit" journey.
// A CliQ transfer times out (the server executes it but the response is
// lost). The customer must see "status unknown", check the status, and be
// debited exactly ONCE. Fails in the student edition (D8 + D4).

import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/data/api/scenario_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a timed-out CliQ transfer is debited exactly once', (tester) async {
    final deps = await launchApp(tester);
    await signIn(tester);

    await tapVisible(tester, find.byKey(AppKeys.dashboardTransferButton));
    await tester.tap(find.byKey(AppKeys.transferTypeCliq));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(AppKeys.transferRecipientField), 'AHMAD');
    await tester.enterText(find.byKey(AppKeys.transferAmountField), '10');
    await tester.tap(find.byKey(AppKeys.transferContinueButton));
    await tester.pumpAndSettle();

    // The network times out while the transfer is being submitted.
    deps.scenario.scenario = ApiScenario.timeout;
    await tester.tap(find.byKey(AppKeys.transferConfirmButton));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.transferUnknown), findsOneWidget);

    // The network recovers; the customer checks the status.
    deps.scenario.scenario = ApiScenario.normal;
    await tester.tap(find.byKey(AppKeys.transferCheckStatusButton));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.transferReceipt), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.transferDoneButton));
    await tester.pumpAndSettle();
    expect(availableBalanceOf(tester, 'acc-current-jod'), 'JOD 2,440.000');
  });
}
