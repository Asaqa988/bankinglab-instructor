import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/app_dependencies.dart';
import '../../core/errors/error_kind.dart';
import '../../core/keys.dart';
import '../../core/money/currency.dart';
import '../../domain/models/account.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/messages.dart';
import '../../shared/widgets/state_views.dart';
import '../accounts/widgets/account_card.dart';
import '../auth/auth_cubit.dart';
import 'open_account_cubit.dart';

class OpenAccountScreen extends StatelessWidget {
  const OpenAccountScreen({super.key, required this.existing});

  final List<Account> existing;

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    return BlocProvider(
      create: (_) => OpenAccountCubit(
        repository: deps.accountRepository,
        rules: deps.accountRules,
        existing: existing,
      ),
      child: const _OpenAccountView(),
    );
  }
}

class _OpenAccountView extends StatelessWidget {
  const _OpenAccountView();

  Future<void> _confirm(BuildContext context, OpenAccountState state) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<OpenAccountCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        key: AppKeys.openAccountConfirmDialog,
        title: Text(l10n.confirmOpenTitle),
        content: Text(l10n.confirmOpenMessage(
          l10n.accountTypeName(state.type!),
          state.currency!.code,
        )),
        actions: [
          TextButton(
            key: AppKeys.openAccountCancelButton,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            key: AppKeys.openAccountConfirmButton,
            style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.confirmButtonShort),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await cubit.submit();
    } else {
      cubit.cancelReview();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<OpenAccountCubit, OpenAccountState>(
      listenWhen: (p, c) => p.step != c.step || p.error != c.error,
      listener: (context, state) {
        if (state.step == OpenAccountStep.review) _confirm(context, state);
        if (state.error == ErrorKind.unauthorized) context.read<AuthCubit>().sessionExpired();
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(l10n.openAccountTitle),
          automaticallyImplyLeading: state.step != OpenAccountStep.success,
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: switch (state.step) {
                OpenAccountStep.success => _SuccessView(account: state.created!),
                OpenAccountStep.failure => MessageView(
                    key: AppKeys.openAccountFailure,
                    icon: Icons.cloud_off_outlined,
                    message: l10n.errorMessage(state.error ?? ErrorKind.unknown),
                    actionLabel: l10n.retry,
                    onAction: context.read<OpenAccountCubit>().submit,
                  ),
                _ => const _Form(),
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cubit = context.read<OpenAccountCubit>();
    final state = context.watch<OpenAccountCubit>().state;
    final submitting = state.step == OpenAccountStep.submitting;
    final rejection = state.rejection;
    final errorText = rejection != null
        ? l10n.openAccountFailureMessage(rejection)
        : state.selectionMissing
            ? l10n.selectTypeAndCurrency
            : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.accountTypeLabel, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final type in AccountType.values)
              ChoiceChip(
                key: AppKeys.openAccountType(type.name),
                label: Text(l10n.accountTypeName(type)),
                selected: state.type == type,
                onSelected: submitting ? null : (_) => cubit.selectType(type),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(l10n.currencyLabel, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final currency in Currency.values)
              ChoiceChip(
                key: AppKeys.openAccountCurrency(currency.name),
                label: Text(currency.code),
                selected: state.currency == currency,
                onSelected: submitting ? null : (_) => cubit.selectCurrency(currency),
              ),
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: 16),
          Text(
            errorText,
            key: AppKeys.openAccountError,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ],
        const SizedBox(height: 32),
        FilledButton(
          key: AppKeys.openAccountContinueButton,
          onPressed: submitting ? null : cubit.review,
          child: submitting
              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(l10n.continueButton),
        ),
      ],
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      key: AppKeys.openAccountSuccess,
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 16),
        Icon(Icons.check_circle, size: 64, color: theme.colorScheme.secondary),
        const SizedBox(height: 12),
        Text(l10n.accountOpenedTitle, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        AccountCard(account: account),
        const SizedBox(height: 24),
        FilledButton(
          key: AppKeys.openAccountDoneButton,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.doneButton),
        ),
      ],
    );
  }
}
