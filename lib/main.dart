import 'package:flutter/material.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/di/app_dependencies.dart';

void main() {
  // The flavor (--flavor dev / staging) decides the environment.
  final config = AppConfig.current();
  runApp(BankingLabApp(dependencies: AppDependencies.create(config: config)));
}
