import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/keys.dart';
import '../../domain/models/account.dart';
import '../../domain/models/bank_transaction.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/messages.dart';
import '../../shared/widgets/status_badge.dart';
import '../transfers/widgets/receipt_card.dart';
import 'history_screen.dart';

/// BR-TH-04: details of one transaction.
class TransactionDetailsScreen extends StatelessWidget {
  const TransactionDetailsScreen({
    super.key,
    required this.transaction,
    required this.accounts,
  });

  final BankTransaction transaction;
  final List<Account> accounts;

  static final _date = DateFormat('yyyy-MM-dd HH:mm', 'en');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = transaction;
    final source = accounts.where((a) => a.id == t.fromAccountId);
    final fromLabel = source.isEmpty
        ? t.fromAccountId
        : '${l10n.accountTypeName(source.first.type)} ${source.first.maskedNumber}';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.transactionDetailsTitle)),
      body: ListView(
        key: AppKeys.transactionDetails,
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(l10n.transactionTypeName(t.type), style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    t.amount.format(),
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  StatusBadge(status: t.status, textKey: AppKeys.transactionDetailsStatus),
                  const Divider(height: 32),
                  DetailRow(label: l10n.reviewFrom, value: fromLabel),
                  DetailRow(label: l10n.reviewTo, value: counterpartyLabel(l10n, t, accounts)),
                  DetailRow(label: l10n.receiptReference, value: t.reference, ltr: true),
                  DetailRow(label: l10n.receiptDate, value: _date.format(t.createdAt), ltr: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
