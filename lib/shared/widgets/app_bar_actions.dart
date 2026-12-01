import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/app_dependencies.dart';
import '../../core/keys.dart';
import '../../features/debug/scenario_sheet.dart';
import '../../features/settings/settings_cubit.dart';
import '../../l10n/generated/app_localizations.dart';

/// Language, theme and (dev environment only) test-scenario buttons.
class AppBarActions extends StatelessWidget {
  const AppBarActions({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.read<SettingsCubit>();
    final isDark = context.select((SettingsCubit c) => c.state.themeMode == ThemeMode.dark);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          key: AppKeys.languageButton,
          onPressed: settings.toggleLanguage,
          child: Text(l10n.changeLanguage),
        ),
        IconButton(
          key: AppKeys.themeButton,
          tooltip: l10n.changeTheme,
          onPressed: settings.toggleTheme,
          icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
        ),
        if (context.read<AppDependencies>().config.showTestScenarios)
          IconButton(
            key: AppKeys.debugButton,
            tooltip: l10n.debugTitle,
            onPressed: () => showScenarioSheet(context),
            icon: const Icon(Icons.bug_report_outlined),
          ),
      ],
    );
  }
}
