import '../../data/api/fake_banking_api.dart';
import '../../data/api/scenario_controller.dart';
import '../../data/repositories/account_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/transaction_repository.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../data/session_store.dart';
import '../../domain/rules/sub_account_rules.dart';
import '../../domain/rules/transfer_rules.dart';
import '../clock.dart';
import '../config/app_config.dart';

/// Every long-lived object the app needs, wired together by hand.
///
/// Constructor-based dependency injection: no service locator, no magic.
/// Tests build their own instance (e.g. with [ScenarioController.instant]).
class AppDependencies {
  AppDependencies({
    required this.scenario,
    required this.api,
    required this.sessionStore,
    required this.rules,
    required this.accountRules,
    required this.authRepository,
    required this.accountRepository,
    required this.transferRepository,
    required this.transactionRepository,
    this.config = AppConfig.dev,
  });

  factory AppDependencies.create({
    ScenarioController? scenario,
    Clock? clock,
    AppConfig config = AppConfig.dev,
  }) {
    final scenarioController = scenario ?? ScenarioController(latency: config.networkLatency);
    const rules = TransferRules();
    const accountRules = SubAccountRules();
    final api = FakeBankingApi(
      scenario: scenarioController,
      clock: clock,
      rules: rules,
      accountRules: accountRules,
    );
    final sessionStore = SessionStore();
    return AppDependencies(
      scenario: scenarioController,
      api: api,
      sessionStore: sessionStore,
      rules: rules,
      accountRules: accountRules,
      authRepository: ApiAuthRepository(api, sessionStore),
      accountRepository: ApiAccountRepository(api, sessionStore),
      transferRepository: ApiTransferRepository(api, sessionStore),
      transactionRepository: ApiTransactionRepository(api, sessionStore),
      config: config,
    );
  }

  final ScenarioController scenario;
  final FakeBankingApi api;
  final SessionStore sessionStore;
  final TransferRules rules;
  final SubAccountRules accountRules;
  final AuthRepository authRepository;
  final AccountRepository accountRepository;
  final TransferRepository transferRepository;
  final TransactionRepository transactionRepository;

  /// Per-environment settings (flavor dev / staging).
  final AppConfig config;
}
