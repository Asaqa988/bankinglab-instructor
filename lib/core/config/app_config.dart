import 'package:flutter/services.dart' show appFlavor;

/// The environments BankingLab can be built for (Session 9).
enum AppEnvironment { dev, staging }

/// Settings that differ per environment.
///
/// The environment comes from the Android flavor:
///   flutter run --flavor dev
///   flutter build apk --flavor staging --release
/// Flutter exposes the flavor name as [appFlavor]. Without a flavor (tests,
/// Windows desktop) the app runs as [AppEnvironment.dev].
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.networkLatency,
    required this.showTestScenarios,
  });

  /// Developers: test scenarios (🐞) available, fast simulated network.
  static const dev = AppConfig(
    environment: AppEnvironment.dev,
    networkLatency: Duration(milliseconds: 600),
    showTestScenarios: true,
  );

  /// Testers: behaves like production (no 🐞 menu), realistic latency.
  static const staging = AppConfig(
    environment: AppEnvironment.staging,
    networkLatency: Duration(milliseconds: 900),
    showTestScenarios: false,
  );

  /// Config for a flavor name such as `"staging"`. Unknown or `null` -> dev.
  factory AppConfig.fromFlavor(String? flavor) => switch (flavor) {
        'staging' => staging,
        _ => dev,
      };

  /// Config for the flavor this app was built with.
  factory AppConfig.current() => AppConfig.fromFlavor(appFlavor);

  final AppEnvironment environment;

  /// Delay of the simulated backend.
  final Duration networkLatency;

  /// Whether the debug "Test scenarios" menu is shown.
  final bool showTestScenarios;

  /// Text of the corner banner, e.g. `DEV`.
  String get bannerLabel => environment.name.toUpperCase();
}
