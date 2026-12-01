import 'package:banking_lab/core/di/app_dependencies.dart';
import 'package:banking_lab/core/theme/app_theme.dart';
import 'package:banking_lab/data/api/scenario_controller.dart';
import 'package:banking_lab/data/repositories/account_repository.dart';
import 'package:banking_lab/data/repositories/auth_repository.dart';
import 'package:banking_lab/data/repositories/transaction_repository.dart';
import 'package:banking_lab/data/repositories/transfer_repository.dart';
import 'package:banking_lab/features/auth/auth_cubit.dart';
import 'package:banking_lab/features/settings/settings_cubit.dart';
import 'package:banking_lab/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps a single [screen] with everything it needs (translations, theme,
/// dependencies). Pass mock repositories to control the data it receives;
/// anything you do not pass uses the zero-delay simulated backend.
///
/// ```dart
/// await pumpScreen(tester, const OpenAccountScreen(existing: []),
///     accounts: mockAccountRepository);
/// ```
Future<AppDependencies> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  AuthRepository? auth,
  AccountRepository? accounts,
  TransferRepository? transfers,
  TransactionRepository? transactions,
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
}) async {
  final base = AppDependencies.create(scenario: ScenarioController.instant());
  final deps = AppDependencies(
    scenario: base.scenario,
    api: base.api,
    sessionStore: base.sessionStore,
    rules: base.rules,
    accountRules: base.accountRules,
    authRepository: auth ?? base.authRepository,
    accountRepository: accounts ?? base.accountRepository,
    transferRepository: transfers ?? base.transferRepository,
    transactionRepository: transactions ?? base.transactionRepository,
    config: base.config,
  );

  // A phone-sized screen.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    RepositoryProvider.value(
      value: deps,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(SettingsState(locale: locale, themeMode: themeMode))),
          BlocProvider(create: (_) => AuthCubit(deps.authRepository)),
        ],
        child: MaterialApp(
          locale: locale,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: screen,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return deps;
}
