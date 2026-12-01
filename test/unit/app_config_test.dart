// Session 9 example: testing environment configuration (flavors).

import 'package:banking_lab/app.dart';
import 'package:banking_lab/core/config/app_config.dart';
import 'package:banking_lab/core/di/app_dependencies.dart';
import 'package:banking_lab/core/keys.dart';
import 'package:banking_lab/data/api/scenario_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig.fromFlavor', () {
    test('"staging" gives the staging config', () {
      final config = AppConfig.fromFlavor('staging');
      expect(config.environment, AppEnvironment.staging);
      expect(config.showTestScenarios, isFalse);
      expect(config.bannerLabel, 'STAGING');
    });

    test('"dev" gives the dev config', () {
      expect(AppConfig.fromFlavor('dev').environment, AppEnvironment.dev);
    });

    test('no flavor (tests, Windows) falls back to dev', () {
      expect(AppConfig.fromFlavor(null), AppConfig.dev);
      expect(AppConfig.current(), AppConfig.dev); // tests run without --flavor
    });

    test('dev shows the test scenarios, staging hides them', () {
      expect(AppConfig.dev.showTestScenarios, isTrue);
      expect(AppConfig.staging.showTestScenarios, isFalse);
    });
  });

  test('AppDependencies uses the latency of the environment', () {
    final deps = AppDependencies.create(config: AppConfig.staging);
    expect(deps.scenario.latency, AppConfig.staging.networkLatency);
    expect(deps.config, AppConfig.staging);
  });

  group('app shell', () {
    Future<void> pumpWith(WidgetTester tester, AppConfig config) async {
      final deps = AppDependencies.create(scenario: ScenarioController.instant(), config: config);
      await tester.pumpWidget(BankingLabApp(dependencies: deps));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the environment banner', (tester) async {
      await pumpWith(tester, AppConfig.staging);
      expect(tester.widget<Banner>(find.byType(Banner)).message, 'STAGING');
    });

    testWidgets('dev shows the 🐞 button', (tester) async {
      await pumpWith(tester, AppConfig.dev);
      expect(find.byKey(AppKeys.debugButton), findsOneWidget);
    });

    testWidgets('staging hides the 🐞 button', (tester) async {
      await pumpWith(tester, AppConfig.staging);
      expect(find.byKey(AppKeys.debugButton), findsNothing);
    });
  });
}
