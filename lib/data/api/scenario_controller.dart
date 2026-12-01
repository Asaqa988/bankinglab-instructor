import 'package:flutter/foundation.dart';

/// Behaviours the simulated backend can be switched into.
/// Selected at runtime from the debug "Test scenarios" sheet.
enum ApiScenario {
  normal,
  slowNetwork,
  networkError,
  timeout,
  unauthorized,
  emptyAccounts,
  pendingTransfers,
  expiredOtp,
}

/// Controls how the simulated API behaves (scenario and network delays).
class ScenarioController extends ChangeNotifier {
  ScenarioController({
    ApiScenario scenario = ApiScenario.normal,
    this.latency = const Duration(milliseconds: 600),
    this.slowLatency = const Duration(seconds: 3),
    this.timeoutAfter = const Duration(seconds: 2),
  }) : _scenario = scenario;

  /// No artificial delays: use this in tests.
  ScenarioController.instant({ApiScenario scenario = ApiScenario.normal})
      : this(
          scenario: scenario,
          latency: Duration.zero,
          slowLatency: Duration.zero,
          timeoutAfter: Duration.zero,
        );

  final Duration latency;
  final Duration slowLatency;
  final Duration timeoutAfter;

  ApiScenario _scenario;
  ApiScenario get scenario => _scenario;

  set scenario(ApiScenario value) {
    if (value == _scenario) return;
    _scenario = value;
    notifyListeners();
  }
}
