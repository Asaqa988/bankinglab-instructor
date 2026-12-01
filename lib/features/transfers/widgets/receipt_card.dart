import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../core/keys.dart';
import '../../../domain/models/bank_transaction.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/messages.dart';

/// Digital receipt shown after a transfer.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({
    super.key,
    required this.transaction,
    required this.fromLabel,
    required this.toLabel,
  });

  final BankTransaction transaction;
  final String fromLabel;
  final String toLabel;

  static final _dateFormat = DateFormat('yyyy-MM-dd HH:mm', 'en');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pending = transaction.status == TransactionStatus.pending;
    final color = pending ? Colors.orange.shade700 : theme.colorScheme.secondary;

    return Card(
      key: AppKeys.transferReceipt,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(pending ? Icons.schedule : Icons.check_circle, size: 64, color: color),
            const SizedBox(height: 12),
            Text(
              pending ? l10n.receiptPendingTitle : l10n.receiptTitle,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              transaction.amount.format(),
              textDirection: TextDirection.ltr,
              style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Divider(height: 32),
            DetailRow(label: l10n.reviewFrom, value: fromLabel),
            DetailRow(label: l10n.reviewTo, value: toLabel),
            DetailRow(label: l10n.receiptReference, value: transaction.reference, ltr: true),
            DetailRow(
              label: l10n.receiptDate,
              value: _dateFormat.format(transaction.createdAt),
              ltr: true,
            ),
            DetailRow(
              label: l10n.receiptStatus,
              value: l10n.statusName(transaction.status),
              valueKey: AppKeys.transferReceiptStatus,
            ),
          ],
        ),
      ),
    );
  }
}

/// A "label ......... value" row used on review and receipt screens.
class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.ltr = false,
    this.valueKey,
  });

  final String label;
  final String value;
  final bool ltr;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              key: valueKey,
              textAlign: TextAlign.end,
              textDirection: ltr ? TextDirection.ltr : null,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
