import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/di/app_dependencies.dart';
import '../../core/errors/error_kind.dart';
import '../../core/keys.dart';
import '../../domain/models/account.dart';
import '../../domain/models/bank_transaction.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/messages.dart';
import '../../shared/widgets/state_views.dart';
import '../../shared/widgets/status_badge.dart';
import '../auth/auth_cubit.dart';
import 'history_cubit.dart';
import 'transaction_details_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.accounts});

  /// Used to label own-account transfers.
  final List<Account> accounts;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          HistoryCubit(context.read<AppDependencies>().transactionRepository)..load(),
      child: _HistoryView(accounts: accounts),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView({required this.accounts});

  final List<Account> accounts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<HistoryCubit, HistoryState>(
      listenWhen: (p, c) => p.error != c.error && c.error == ErrorKind.unauthorized,
      listener: (context, _) => context.read<AuthCubit>().sessionExpired(),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.historyTitle)),
        body: Column(
          children: [
            const _FilterBar(),
            Expanded(
              child: BlocBuilder<HistoryCubit, HistoryState>(
                builder: (context, state) {
                  if (state.isLoading) return const LoadingView(key: AppKeys.historyLoading);
                  if (state.error != null) {
                    return MessageView(
                      key: AppKeys.historyError,
                      icon: Icons.cloud_off_outlined,
                      message: l10n.errorMessage(state.error!),
                      actionLabel: l10n.retry,
                      onAction: context.read<HistoryCubit>().load,
                    );
                  }
                  final visible = state.visible;
                  if (visible.isEmpty) {
                    return MessageView(
                      key: AppKeys.historyEmpty,
                      icon: Icons.receipt_long_outlined,
                      message: l10n.historyEmpty,
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: context.read<HistoryCubit>().load,
                    child: ListView.separated(
                      key: AppKeys.historyList,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
                      itemBuilder: (context, index) =>
                          TransactionTile(transaction: visible[index], accounts: accounts),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<HistoryCubit>();
    final selected = context.select((HistoryCubit c) => c.state.filter);
    final options = <(String, TransactionStatus?, String)>[
      ('all', null, l10n.filterAll),
      ('success', TransactionStatus.success, l10n.statusSuccess),
      ('pending', TransactionStatus.pending, l10n.statusPending),
      ('failed', TransactionStatus.failed, l10n.statusFailed),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (final (name, status, label) in options)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                key: AppKeys.historyFilter(name),
                label: Text(label),
                selected: selected == status,
                onSelected: (_) => cubit.setFilter(status),
              ),
            ),
        ],
      ),
    );
  }
}

/// Label for the other side of a transaction.
String counterpartyLabel(AppLocalizations l10n, BankTransaction t, List<Account> accounts) {
  if (t.type == TransactionType.cliq) {
    return '${t.counterpartyName ?? ''} (${t.counterpartyId ?? ''})';
  }
  final match = accounts.where((a) => a.id == t.toAccountId);
  return match.isEmpty
      ? l10n.transactionTypeOwn
      : '${l10n.accountTypeName(match.first.type)} ${match.first.maskedNumber}';
}

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, required this.accounts});

  final BankTransaction transaction;
  final List<Account> accounts;

  static final _date = DateFormat('yyyy-MM-dd HH:mm', 'en');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = transaction;
    return ListTile(
      key: AppKeys.historyItem(t.id),
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.secondaryContainer,
        child: Icon(
          t.type == TransactionType.cliq ? Icons.bolt : Icons.swap_horiz,
          color: theme.colorScheme.onSecondaryContainer,
        ),
      ),
      title: Text(counterpartyLabel(l10n, t, accounts), maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(_date.format(t.createdAt), textDirection: TextDirection.ltr),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '-${t.amount.format()}',
            textDirection: TextDirection.ltr,
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          StatusBadge(status: t.status, textKey: AppKeys.historyItemStatus(t.id)),
        ],
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TransactionDetailsScreen(transaction: t, accounts: accounts),
        ),
      ),
    );
  }
}
