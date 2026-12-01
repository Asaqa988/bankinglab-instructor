import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/app_dependencies.dart';
import '../../core/keys.dart';
import '../../data/api/scenario_controller.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/messages.dart';

/// Debug-only sheet to switch the simulated backend's behaviour.
Future<void> showScenarioSheet(BuildContext context) {
  final deps = context.read<AppDependencies>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => _ScenarioSheet(deps: deps),
  );
}

class _ScenarioSheet extends StatelessWidget {
  const _ScenarioSheet({required this.deps});

  final AppDependencies deps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: ListenableBuilder(
        listenable: deps.scenario,
        builder: (context, _) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(l10n.debugTitle, style: Theme.of(context).textTheme.titleLarge),
              ),
              for (final scenario in ApiScenario.values)
                ListTile(
                  key: AppKeys.scenarioTile(scenario.name),
                  title: Text(l10n.scenarioName(scenario)),
                  leading: Icon(
                    deps.scenario.scenario == scenario
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  selected: deps.scenario.scenario == scenario,
                  onTap: () => deps.scenario.scenario = scenario,
                ),
              const Divider(),
              ListTile(
                key: AppKeys.resetDataButton,
                leading: const Icon(Icons.restart_alt),
                title: Text(l10n.debugReset),
                onTap: () {
                  deps.api.reset();
                  deps.scenario.scenario = ApiScenario.normal;
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(l10n.debugResetDone)));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
