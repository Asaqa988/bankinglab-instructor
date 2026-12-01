import 'package:flutter/material.dart';

import '../../../core/keys.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/models/account.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/messages.dart';

/// Balance card for one account.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key, required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    const onCard = Colors.white;
    final hasHold = account.balance != account.availableBalance;

    return Semantics(
      container: true,
      label: '${l10n.accountTypeName(account.type)}, ${account.maskedNumber}, '
          '${l10n.availableBalance} ${account.availableBalance.format()}',
      excludeSemantics: true,
      child: Container(
        key: AppKeys.accountCard(account.id),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.accountTypeName(account.type),
                    style: textTheme.titleMedium?.copyWith(color: onCard),
                  ),
                ),
                _CurrencyChip(code: account.currency.code),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              account.maskedNumber,
              textDirection: TextDirection.ltr,
              style: textTheme.bodySmall?.copyWith(color: onCard.withValues(alpha: 0.75)),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.availableBalance,
              style: textTheme.labelMedium?.copyWith(color: onCard.withValues(alpha: 0.75)),
            ),
            Text(
              account.availableBalance.format(),
              key: AppKeys.accountAvailableBalance(account.id),
              textDirection: TextDirection.ltr,
              style: textTheme.headlineSmall?.copyWith(color: onCard, fontWeight: FontWeight.w600),
            ),
            if (hasHold) ...[
              const SizedBox(height: 4),
              Text(
                '${l10n.ledgerBalance}: ${account.balance.format()}',
                style: textTheme.bodySmall?.copyWith(color: onCard.withValues(alpha: 0.75)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(code, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      );
}
