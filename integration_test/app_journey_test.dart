// Session 6: a complete user journey on a real device / desktop.
//
//   flutter test integration_test -d windows
//   flutter test integration_test -d <android-emulator-id>
//
// Journey: login -> open a sub-account -> transfer money -> verify history.

import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/features/history/history_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('login, open account, transfer, verify history', (tester) async {
    await launchApp(tester);

    // 1. Login + OTP
    await signIn(tester);
    expect(find.byKey(AppKeys.dashboardAccountList), findsOneWidget);
    expect(availableBalanceOf(tester, 'acc-current-jod'), 'JOD 2,450.000');

    // 2. Open a Savings USD sub-account
    await tapVisible(tester, find.byKey(AppKeys.dashboardOpenAccountButton));
    await tester.tap(find.byKey(AppKeys.openAccountType('savings')));
    await tester.tap(find.byKey(AppKeys.openAccountCurrency('usd')));
    await tester.pump();
    await tester.tap(find.byKey(AppKeys.openAccountContinueButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openAccountConfirmButton));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.openAccountSuccess), findsOneWidget);
    await tester.tap(find.byKey(AppKeys.openAccountDoneButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('USD 0.00'), findsOneWidget);

    // 3. Transfer 100 JOD Current -> Savings
    await tapVisible(tester, find.byKey(AppKeys.dashboardTransferButton));
    await selectDropdownItem(tester, AppKeys.transferDestinationDropdown, 'transfer.destination.acc-savings-jod');
    await tester.enterText(find.byKey(AppKeys.transferAmountField), '100');
    await tester.tap(find.byKey(AppKeys.transferContinueButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.transferConfirmButton));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.transferReceipt), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(AppKeys.transferReceiptStatus)).data, 'Successful');
    await tester.tap(find.byKey(AppKeys.transferDoneButton));
    await tester.pumpAndSettle();

    // Balances refreshed on return.
    expect(availableBalanceOf(tester, 'acc-current-jod'), 'JOD 2,350.000');
    expect(availableBalanceOf(tester, 'acc-savings-jod'), 'JOD 10,100.000');

    // 4. History: the newest transaction is our transfer, Successful.
    await tapVisible(tester, find.byKey(AppKeys.dashboardHistoryButton));
    final newest = find.byType(TransactionTile).first;
    expect(find.descendant(of: newest, matching: find.text('-JOD 100.000')), findsOneWidget);
    await tester.tap(newest);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(AppKeys.transactionDetailsStatus)).data, 'Successful');
  });
}
