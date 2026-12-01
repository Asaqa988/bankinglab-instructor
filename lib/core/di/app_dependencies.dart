import '../../data/api/mock_banking_api.dart';
import '../../data/api/scenario_controller.dart';
import '../../data/repositories/account_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/transfer_repository.dart';
import '../../data/session_store.dart';
import '../../domain/rules/transfer_rules.dart';
import '../clock.dart';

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
    required this.authRepository,
    required this.accountRepository,
    required this.transferRepository,
  });

  factory AppDependencies.create({ScenarioController? scenario, Clock? clock}) {
    final scenarioController = scenario ?? ScenarioController();
    const rules = TransferRules();
    final api = MockBankingApi(scenario: scenarioController, clock: clock, rules: rules);
    final sessionStore = SessionStore();
    return AppDependencies(
      scenario: scenarioController,
      api: api,
      sessionStore: sessionStore,
      rules: rules,
      authRepository: ApiAuthRepository(api, sessionStore),
      accountRepository: ApiAccountRepository(api, sessionStore),
      transferRepository: ApiTransferRepository(api, sessionStore),
    );
  }

  final ScenarioController scenario;
  final MockBankingApi api;
  final SessionStore sessionStore;
  final TransferRules rules;
  final AuthRepository authRepository;
  final AccountRepository accountRepository;
  final TransferRepository transferRepository;
}
