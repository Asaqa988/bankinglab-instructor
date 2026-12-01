// @instructor-only
// Reference widget tests for the remaining UI paths: form validation,
// keyboard submit, OTP errors, logout, error + retry views, transfer
// failure view, history edge cases, the debug scenario sheet, and the
// language / theme buttons.

import 'package:banking_lab/app.dart';
import 'package:banking_lab/core/di/app_dependencies.dart';
import 'package:banking_lab/core/errors/error_kind.dart';
import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/core/money/currency.dart';
import 'package:banking_lab/data/api/api_exceptions.dart';
import 'package:banking_lab/data/api/scenario_controller.dart';
import 'package:banking_lab/data/api/seed_data.dart';
import 'package:banking_lab/domain/models/account.dart';
import 'package:banking_lab/domain/models/bank_transaction.dart';
import 'package:banking_lab/domain/models/transfer.dart';
import 'package:banking_lab/domain/rules/transfer_rules.dart';
import 'package:banking_lab/features/auth/auth_cubit.dart';
import 'package:banking_lab/features/history/history_screen.dart';
import 'package:banking_lab/features/open_account/open_account_screen.dart';
import 'package:banking_lab/features/transfers/transfer_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_data.dart';

/// Shows a "home" page and immediately pushes [child] on top of it, so a
/// screen that pops itself has somewhere to go back to.
class _PushOnStart extends StatefulWidget {
  const _PushOnStart(this.child);
  final Widget child;

  @override
  State<_PushOnStart> createState() => _PushOnStartState();
}

class _PushOnStartState extends State<_PushOnStart> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => widget.child)),
    );
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: Text('home', key: Key('home')));
}

AuthState authStateOf(WidgetTester tester, Finder within) =>
    tester.element(within).read<AuthCubit>().state;

void main() {
  setUpAll(registerFallbacks);

  // ------------------------------------------------------------ full app

  group('full app', () {
    late AppDependencies deps;

    setUp(() => deps = AppDependencies.create(scenario: ScenarioController.instant()));

    Future<void> pumpApp(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(BankingLabApp(dependencies: deps));
      await tester.pumpAndSettle();
    }

    Future<void> credentials(WidgetTester tester) async {
      await tester.enterText(find.byKey(AppKeys.loginUsernameField), 'demo');
      await tester.enterText(find.byKey(AppKeys.loginPasswordField), 'demo123');
      await tester.tap(find.byKey(AppKeys.loginSubmitButton));
      await tester.pumpAndSettle();
    }

    Future<void> signIn(WidgetTester tester) async {
      await credentials(tester);
      await tester.enterText(find.byKey(AppKeys.otpField), '123456');
      await tester.tap(find.byKey(AppKeys.otpSubmitButton));
      await tester.pumpAndSettle();
    }

    testWidgets('login: empty fields show "required" and do not call the server', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(AppKeys.loginSubmitButton));
      await tester.pump();

      expect(find.text('This field is required'), findsNWidgets(2));
      expect(find.byKey(AppKeys.otpField), findsNothing);
    });

    testWidgets('login: pressing Done on the keyboard submits', (tester) async {
      await pumpApp(tester);

      await tester.enterText(find.byKey(AppKeys.loginUsernameField), 'demo');
      await tester.enterText(find.byKey(AppKeys.loginPasswordField), 'demo123');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.otpField), findsOneWidget);
    });

    testWidgets('OTP: a wrong code shows the error and stays on OTP', (tester) async {
      await pumpApp(tester);
      await credentials(tester);

      await tester.enterText(find.byKey(AppKeys.otpField), '000000');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.otpErrorText), findsOneWidget);
      expect(find.text('The verification code is incorrect.'), findsOneWidget);
    });

    testWidgets('OTP: fewer than 6 digits is a validation error', (tester) async {
      await pumpApp(tester);
      await credentials(tester);

      await tester.enterText(find.byKey(AppKeys.otpField), '123');
      await tester.tap(find.byKey(AppKeys.otpSubmitButton));
      await tester.pump();

      expect(find.text('Enter the 6-digit code'), findsOneWidget);
    });

    testWidgets('OTP: back returns to the login screen', (tester) async {
      await pumpApp(tester);
      await credentials(tester);

      await tester.tap(find.byKey(AppKeys.otpBackButton));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.loginSubmitButton), findsOneWidget);
    });

    testWidgets('dashboard: logout returns to login without an error', (tester) async {
      await pumpApp(tester);
      await signIn(tester);

      await tester.tap(find.byKey(AppKeys.logoutButton));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.loginSubmitButton), findsOneWidget);
      expect(find.byKey(AppKeys.loginErrorText), findsNothing);
    });

    testWidgets('dashboard: network error shows Try again, which recovers', (tester) async {
      await pumpApp(tester);
      await signIn(tester);

      deps.scenario.scenario = ApiScenario.networkError;
      await tester.drag(find.byKey(AppKeys.dashboardAccountList), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.dashboardError), findsOneWidget);

      deps.scenario.scenario = ApiScenario.normal;
      await tester.tap(find.byKey(AppKeys.retryButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.dashboardAccountList), findsOneWidget);
    });

    testWidgets('app bar: language and theme buttons switch Arabic and dark mode', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(AppKeys.languageButton));
      await tester.pumpAndSettle();
      expect(find.text('تسجيل الدخول'), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.themeButton));
      await tester.pumpAndSettle();
      final theme = Theme.of(tester.element(find.byKey(AppKeys.loginSubmitButton)));
      expect(theme.brightness, Brightness.dark);
    });

    testWidgets('debug sheet: choosing a scenario changes the backend; reset restores', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byKey(AppKeys.debugButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.scenarioTile('networkError')));
      await tester.pumpAndSettle();
      expect(deps.scenario.scenario, ApiScenario.networkError);

      await tester.ensureVisible(find.byKey(AppKeys.resetDataButton));
      await tester.tap(find.byKey(AppKeys.resetDataButton));
      await tester.pumpAndSettle();
      expect(deps.scenario.scenario, ApiScenario.normal);
      expect(find.text('Test data has been reset'), findsOneWidget);
    });
  });

  // ------------------------------------------------------- transfer screen

  group('transfer screen', () {
    late MockTransferRepository repository;

    setUp(() => repository = MockTransferRepository());

    Future<void> pump(WidgetTester tester) => pumpScreen(
          tester,
          _PushOnStart(TransferScreen(accounts: SeedData.accounts())),
          transfers: repository,
        );

    Future<void> reviewOwn(WidgetTester tester) async {
      await tester.tap(find.byKey(AppKeys.transferDestinationDropdown));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transfer.destination.acc-savings-jod')).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(AppKeys.transferAmountField), '100');
      await tester.tap(find.byKey(AppKeys.transferContinueButton));
      await tester.pumpAndSettle();
    }

    testWidgets('changing the source account updates the available amount', (tester) async {
      await pump(tester);

      await tester.tap(find.byKey(AppKeys.transferSourceDropdown));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transfer.source.acc-savings-jod')).last);
      await tester.pumpAndSettle();

      expect(find.textContaining('10,000.000'), findsOneWidget);
    });

    testWidgets('business rejection: message, no retry, Edit returns to the form', (tester) async {
      when(() => repository.submitTransfer(any()))
          .thenThrow(const TransferRejectedException(TransferFailure.dailyLimitExceeded));
      await pump(tester);
      await reviewOwn(tester);

      await tester.tap(find.byKey(AppKeys.transferConfirmButton));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.transferFailure), findsOneWidget);
      expect(find.text('This transfer exceeds your daily CliQ limit.'), findsOneWidget);
      expect(find.byKey(AppKeys.transferRetryButton), findsNothing);

      await tester.tap(find.byKey(AppKeys.transferEditButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.transferContinueButton), findsOneWidget);
    });

    testWidgets('network failure: Try again resends and succeeds', (tester) async {
      var calls = 0;
      when(() => repository.submitTransfer(any())).thenAnswer((_) async {
        if (calls++ == 0) throw const NetworkException();
        return testTransaction(type: TransactionType.ownTransfer);
      });
      await pump(tester);
      await reviewOwn(tester);

      await tester.tap(find.byKey(AppKeys.transferConfirmButton));
      await tester.pumpAndSettle();
      expect(find.text('No connection. Check your network and try again.'), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.transferRetryButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.transferReceipt), findsOneWidget);
    });

    testWidgets('CliQ lookup network error is shown on the form', (tester) async {
      when(() => repository.lookupRecipient(any())).thenThrow(const NetworkException());
      await pump(tester);

      await tester.tap(find.byKey(AppKeys.transferTypeCliq));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(AppKeys.transferRecipientField), 'AHMAD');
      await tester.enterText(find.byKey(AppKeys.transferAmountField), '10');
      await tester.tap(find.byKey(AppKeys.transferContinueButton));
      await tester.pumpAndSettle();

      expect(find.text('No connection. Check your network and try again.'), findsOneWidget);
      expect(find.byKey(AppKeys.transferContinueButton), findsOneWidget);
    });

    testWidgets('status unknown: Done goes back', (tester) async {
      when(() => repository.submitTransfer(any())).thenThrow(const ApiTimeoutException());
      await pump(tester);
      await reviewOwn(tester);
      await tester.tap(find.byKey(AppKeys.transferConfirmButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppKeys.transferDoneButton));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home')), findsOneWidget);
    });

    testWidgets('receipt: Done goes back', (tester) async {
      when(() => repository.submitTransfer(any()))
          .thenAnswer((_) async => testTransaction(type: TransactionType.ownTransfer));
      await pump(tester);
      await reviewOwn(tester);
      await tester.tap(find.byKey(AppKeys.transferConfirmButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppKeys.transferDoneButton));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home')), findsOneWidget);
    });

    testWidgets('a 401 during submit expires the session', (tester) async {
      when(() => repository.submitTransfer(any())).thenThrow(const UnauthorizedException());
      await pump(tester);
      await reviewOwn(tester);

      await tester.tap(find.byKey(AppKeys.transferConfirmButton));
      await tester.pumpAndSettle();

      expect(authStateOf(tester, find.byKey(const Key('home'), skipOffstage: false)).error, ErrorKind.unauthorized);
    });

    testWidgets('CliQ review shows the recipient name and identifier', (tester) async {
      when(() => repository.lookupRecipient(any()))
          .thenAnswer((_) async => const CliqRecipient(identifier: 'SARA22', name: 'Sara Khalil'));
      await pump(tester);

      await tester.tap(find.byKey(AppKeys.transferTypeCliq));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(AppKeys.transferRecipientField), 'sara22');
      await tester.enterText(find.byKey(AppKeys.transferAmountField), '5');
      await tester.tap(find.byKey(AppKeys.transferContinueButton));
      await tester.pumpAndSettle();

      expect(find.text('Sara Khalil (SARA22)'), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.transferEditButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.transferRecipientField), findsOneWidget);
    });
  });

  // --------------------------------------------------------------- history

  group('history', () {
    late MockTransactionRepository repository;

    setUp(() => repository = MockTransactionRepository());

    testWidgets('a 401 while loading expires the session', (tester) async {
      // Throw ASYNCHRONOUSLY, like the real repository. With thenThrow the
      // error would be emitted while the screen is still being built,
      // before its listener exists.
      when(() => repository.fetchTransactions())
          .thenAnswer((_) async => throw const UnauthorizedException());
      await pumpScreen(tester, _PushOnStart(HistoryScreen(accounts: SeedData.accounts())),
          transactions: repository);

      expect(authStateOf(tester, find.byKey(const Key('home'), skipOffstage: false)).error, ErrorKind.unauthorized);
    });

    testWidgets('unknown accounts fall back to generic labels', (tester) async {
      when(() => repository.fetchTransactions())
          .thenAnswer((_) async => [testTransaction(id: 'o', type: TransactionType.ownTransfer)]);
      await pumpScreen(tester, const HistoryScreen(accounts: []), transactions: repository);

      expect(find.text('Transfer between my accounts'), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.historyItem('o')));
      await tester.pumpAndSettle();
      expect(find.text('acc-current-jod'), findsOneWidget);
    });

    testWidgets('retry after an error loads the list', (tester) async {
      var calls = 0;
      when(() => repository.fetchTransactions()).thenAnswer((_) async {
        if (calls++ == 0) throw const NetworkException();
        return [testTransaction(id: 's')];
      });
      await pumpScreen(tester, HistoryScreen(accounts: SeedData.accounts()), transactions: repository);
      expect(find.byKey(AppKeys.historyError), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.retryButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.historyItem('s')), findsOneWidget);
    });
  });

  // ---------------------------------------------------------- open account

  group('open account', () {
    testWidgets('network error shows Try again, which opens the account', (tester) async {
      final repository = MockAccountRepository();
      var calls = 0;
      when(() => repository.openAccount(type: any(named: 'type'), currency: any(named: 'currency')))
          .thenAnswer((_) async {
        if (calls++ == 0) throw const NetworkException();
        return testAccount(id: 'acc-new', type: AccountType.savings, currency: Currency.usd, balance: '0');
      });
      await pumpScreen(tester, OpenAccountScreen(existing: SeedData.accounts()), accounts: repository);

      await tester.tap(find.byKey(AppKeys.openAccountType('savings')));
      await tester.tap(find.byKey(AppKeys.openAccountCurrency('usd')));
      await tester.pump();
      await tester.tap(find.byKey(AppKeys.openAccountContinueButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.openAccountConfirmButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.openAccountFailure), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.retryButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.openAccountSuccess), findsOneWidget);
    });

    testWidgets('Done on success goes back', (tester) async {
      final repository = MockAccountRepository();
      when(() => repository.openAccount(type: any(named: 'type'), currency: any(named: 'currency')))
          .thenAnswer((_) async => testAccount(id: 'acc-new', type: AccountType.savings, currency: Currency.usd, balance: '0'));
      await pumpScreen(tester, _PushOnStart(OpenAccountScreen(existing: SeedData.accounts())),
          accounts: repository);

      await tester.tap(find.byKey(AppKeys.openAccountType('savings')));
      await tester.tap(find.byKey(AppKeys.openAccountCurrency('usd')));
      await tester.pump();
      await tester.tap(find.byKey(AppKeys.openAccountContinueButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.openAccountConfirmButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.openAccountDoneButton));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home')), findsOneWidget);
    });
  });
}
