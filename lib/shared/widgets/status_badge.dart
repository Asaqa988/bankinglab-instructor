import 'package:flutter/material.dart';

import '../../domain/models/bank_transaction.dart';
import '../../l10n/generated/app_localizations.dart';
import '../messages.dart';

/// Coloured pill showing a transaction status.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.textKey});

  final TransactionStatus status;
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (Color color, IconData icon) = switch (status) {
      TransactionStatus.success => (const Color(0xFF138A5E), Icons.check_circle_outline),
      TransactionStatus.pending => (const Color(0xFFB26A00), Icons.schedule),
      TransactionStatus.failed => (const Color(0xFFC62828), Icons.cancel_outlined),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            l10n.statusName(status),
            key: textKey,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
