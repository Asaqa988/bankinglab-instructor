import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/app_dependencies.dart';
import '../../core/errors/error_kind.dart';
import '../../core/keys.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/messages.dart';
import '../../shared/widgets/app_bar_actions.dart';
import '../../shared/widgets/state_views.dart';
import '../auth/auth_cubit.dart';
import '../transfers/transfer_screen.dart';
import 'accounts_cubit.dart';
import 'widgets/account_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AccountsCubit(context.read<AppDependencies>().accountRepository)..load(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  Future<void> _openTransfer(BuildContext context, AccountsState state) async {
    final cubit = context.read<AccountsCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TransferScreen(accounts: state.accounts)),
    );
    if (cubit.isClosed) return;
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = context.select((AuthCubit c) => c.state.session?.customerName ?? '');

    return BlocListener<AccountsCubit, AccountsState>(
      listenWhen: (_, s) => s.error == ErrorKind.unauthorized,
      listener: (context, _) => context.read<AuthCubit>().sessionExpired(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.dashboardGreeting(name)),
          actions: [
            const AppBarActions(),
            IconButton(
              key: AppKeys.logoutButton,
              tooltip: l10n.logout,
              icon: const Icon(Icons.logout),
              onPressed: () => context.read<AuthCubit>().logout(),
            ),
          ],
        ),
        body: BlocBuilder<AccountsCubit, AccountsState>(
          builder: (context, state) => switch (state.status) {
            AccountsStatus.initial || AccountsStatus.loading =>
              const LoadingView(key: AppKeys.dashboardLoading),
            AccountsStatus.failure => MessageView(
                key: AppKeys.dashboardError,
                icon: Icons.cloud_off_outlined,
                message: l10n.errorMessage(state.error ?? ErrorKind.unknown),
                actionLabel: l10n.retry,
                onAction: context.read<AccountsCubit>().load,
              ),
            AccountsStatus.empty => MessageView(
                key: AppKeys.dashboardEmpty,
                icon: Icons.account_balance_wallet_outlined,
                message: l10n.accountsEmpty,
                actionLabel: l10n.retry,
                onAction: context.read<AccountsCubit>().load,
              ),
            AccountsStatus.success => RefreshIndicator(
                onRefresh: context.read<AccountsCubit>().load,
                child: ListView(
                  key: AppKeys.dashboardAccountList,
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(l10n.myAccounts, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    for (final account in state.accounts) ...[
                      AccountCard(account: account),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      key: AppKeys.dashboardTransferButton,
                      onPressed: () => _openTransfer(context, state),
                      icon: const Icon(Icons.swap_horiz),
                      label: Text(l10n.transferMoney),
                    ),
                  ],
                ),
              ),
          },
        ),
      ),
    );
  }
}
