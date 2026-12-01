import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/app_dependencies.dart';

void main() {
  runApp(BankingLabApp(dependencies: AppDependencies.create()));
}
