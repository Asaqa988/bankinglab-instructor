import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/app_dependencies.dart';
import '../../core/errors/error_kind.dart';
import '../../core/keys.dart';
import '../../domain/models/account.dart';
import '../../domain/models/transfer.dart';
import '../../domain/rules/transfer_rules.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/messages.dart';
import '../auth/auth_cubit.dart';
import 'transfer_cubit.dart';
import 'widgets/receipt_card.dart';

class TransferScreen extends StatelessWidget {
  const TransferScreen({super.key, required this.accounts});

  final List<Account> accounts;

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    return BlocProvider(
      create: (_) => TransferCubit(
        repository: deps.transferRepository,
        rules: deps.rules,
        accounts: accounts,
      ),
      child: const _TransferView(),
    );
  }
}

class _TransferView extends StatelessWidget {
  const _TransferView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<TransferCubit, TransferState>(
      listenWhen: (p, c) => p.error != c.error && c.error == ErrorKind.unauthorized,
      listener: (context, _) => context.read<AuthCubit>().sessionExpired(),
      child: BlocBuilder<TransferCubit, TransferState>(
        builder: (context, state) {
          final body = switch (state.step) {
            TransferStep.form || TransferStep.lookingUp => const _TransferForm(),
            TransferStep.review || TransferStep.submitting => const _ReviewView(),
            TransferStep.success => const _SuccessView(),
            TransferStep.failure => const _FailureView(),
            TransferStep.unknown => const _UnknownView(),
          };
          return PopScope(
            canPop: !state.isBusy,
            child: Scaffold(
              appBar: AppBar(
                title: Text(state.step == TransferStep.review || state.step == TransferStep.submitting
                    ? l10n.reviewTitle
                    : l10n.transferTitle),
                automaticallyImplyLeading: state.step != TransferStep.success,
              ),
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: body,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

String _accountLabel(AppLocalizations l10n, Account account) =>
    '${l10n.accountTypeName(account.type)} ${account.maskedNumber} (${account.currency.code})';

// ------------------------------------------------------------------ form

class _TransferForm extends StatefulWidget {
  const _TransferForm();

  @override
  State<_TransferForm> createState() => _TransferFormState();
}

class _TransferFormState extends State<_TransferForm> {
  late final TextEditingController _amount;
  late final TextEditingController _recipient;

  @override
  void initState() {
    super.initState();
    final state = context.read<TransferCubit>().state;
    _amount = TextEditingController(text: state.amountText);
    _recipient = TextEditingController(text: state.recipientInput);
  }

  @override
  void dispose() {
    _amount.dispose();
    _recipient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TransferCubit>();
    final state = context.watch<TransferCubit>().state;
    final busy = state.isBusy;
    String? failureText(TransferFailure? f) => f == null ? null : l10n.transferFailureMessage(f);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<TransferType>(
          segments: [
            ButtonSegment(
              value: TransferType.own,
              label: Text(l10n.transferTypeOwn, key: AppKeys.transferTypeOwn),
              icon: const Icon(Icons.swap_horiz),
            ),
            ButtonSegment(
              value: TransferType.cliq,
              label: Text(l10n.transferTypeCliq, key: AppKeys.transferTypeCliq),
              icon: const Icon(Icons.bolt),
            ),
          ],
          selected: {state.type},
          onSelectionChanged: busy ? null : (s) => cubit.changeType(s.first),
        ),
        const SizedBox(height: 20),
        _AccountPicker(
          dropdownKey: AppKeys.transferSourceDropdown,
          label: l10n.fromAccount,
          accounts: state.accounts,
          value: state.source,
          enabled: !busy,
          onChanged: cubit.selectSource,
          helperText: l10n.availableAmount(state.source.availableBalance.format()),
        ),
        const SizedBox(height: 16),
        if (state.type == TransferType.own)
          _AccountPicker(
            dropdownKey: AppKeys.transferDestinationDropdown,
            label: l10n.toAccount,
            accounts: state.accounts.where((a) => a.id != state.source.id).toList(),
            value: state.destination?.id == state.source.id ? null : state.destination,
            enabled: !busy,
            onChanged: cubit.selectDestination,
            errorText: failureText(state.destinationError),
          )
        else
          TextField(
            key: AppKeys.transferRecipientField,
            controller: _recipient,
            enabled: !busy,
            textDirection: TextDirection.ltr,
            onChanged: cubit.recipientChanged,
            decoration: InputDecoration(
              labelText: l10n.cliqRecipientLabel,
              hintText: l10n.cliqRecipientHint,
              prefixIcon: const Icon(Icons.person_search_outlined),
              errorText: failureText(state.recipientError),
            ),
          ),
        const SizedBox(height: 16),
        TextField(
          key: AppKeys.transferAmountField,
          controller: _amount,
          enabled: !busy,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
          onChanged: cubit.amountChanged,
          decoration: InputDecoration(
            labelText: l10n.amountLabel,
            suffixText: state.source.currency.code,
            prefixIcon: const Icon(Icons.payments_outlined),
            errorText: failureText(state.amountError),
          ),
        ),
        if (state.error != null) ...[
          const SizedBox(height: 16),
          Text(
            l10n.errorMessage(state.error!),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(
          key: AppKeys.transferContinueButton,
          onPressed: busy ? null : cubit.review,
          child: state.step == TransferStep.lookingUp
              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(l10n.continueButton),
        ),
      ],
    );
  }
}

class _AccountPicker extends StatelessWidget {
  const _AccountPicker({
    required this.dropdownKey,
    required this.label,
    required this.accounts,
    required this.value,
    required this.enabled,
    required this.onChanged,
    this.helperText,
    this.errorText,
  });

  final Key dropdownKey;
  final String label;
  final List<Account> accounts;
  final Account? value;
  final bool enabled;
  final ValueChanged<Account> onChanged;
  final String? helperText;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        errorText: errorText,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Account>(
          key: dropdownKey,
          isExpanded: true,
          value: value,
          hint: Text(l10n.selectAccount),
          onChanged: enabled ? (a) => a == null ? null : onChanged(a) : null,
          items: [
            for (final account in accounts)
              DropdownMenuItem(
                key: Key('${(dropdownKey as ValueKey<String>).value}.${account.id}'),
                value: account,
                child: Text(_accountLabel(l10n, account), overflow: TextOverflow.ellipsis),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- review

class _ReviewView extends StatelessWidget {
  const _ReviewView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TransferCubit>();
    final state = context.watch<TransferCubit>().state;
    final submitting = state.step == TransferStep.submitting;

    return ListView(
      key: AppKeys.transferReview,
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  state.amount?.format() ?? '',
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Divider(height: 32),
                DetailRow(
                  label: l10n.reviewType,
                  value: state.type == TransferType.own ? l10n.transferTypeOwn : l10n.transferTypeCliq,
                ),
                DetailRow(label: l10n.reviewFrom, value: _accountLabel(l10n, state.source)),
                DetailRow(label: l10n.reviewTo, value: _destinationLabel(l10n, state)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: AppKeys.transferConfirmButton,
          onPressed: submitting ? null : cubit.confirm,
          child: submitting
              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
              : Text(l10n.confirmButton),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          key: AppKeys.transferEditButton,
          onPressed: submitting ? null : cubit.edit,
          child: Text(l10n.editButton),
        ),
      ],
    );
  }
}

String _destinationLabel(AppLocalizations l10n, TransferState state) {
  if (state.type == TransferType.own) {
    final destination = state.destination;
    return destination == null ? '' : _accountLabel(l10n, destination);
  }
  final recipient = state.recipient;
  return recipient == null ? '' : '${recipient.name} (${recipient.identifier})';
}

// ---------------------------------------------------------------- result

class _SuccessView extends StatelessWidget {
  const _SuccessView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<TransferCubit>().state;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ReceiptCard(
          transaction: state.receipt!,
          fromLabel: _accountLabel(l10n, state.source),
          toLabel: _destinationLabel(l10n, state),
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: AppKeys.transferDoneButton,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.doneButton),
        ),
      ],
    );
  }
}

/// Timeout: the transfer may or may not have happened (BR-TR-11).
/// "Check status" re-sends the SAME request; the backend's idempotency
/// returns the original result instead of moving money again.
class _UnknownView extends StatelessWidget {
  const _UnknownView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cubit = context.read<TransferCubit>();
    return ListView(
      key: AppKeys.transferUnknown,
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 24),
        Icon(Icons.help_outline, size: 64, color: Colors.orange.shade700),
        const SizedBox(height: 12),
        Text(l10n.transferUnknownTitle, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(l10n.transferUnknownMessage, textAlign: TextAlign.center),
        const SizedBox(height: 32),
        FilledButton(
          key: AppKeys.transferCheckStatusButton,
          onPressed: cubit.confirm,
          child: Text(l10n.checkStatusButton),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          key: AppKeys.transferDoneButton,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.doneButton),
        ),
      ],
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cubit = context.read<TransferCubit>();
    final state = context.watch<TransferCubit>().state;
    final rejection = state.rejection;
    final message = rejection != null
        ? l10n.transferFailureMessage(rejection)
        : l10n.errorMessage(state.error ?? ErrorKind.unknown);

    return ListView(
      key: AppKeys.transferFailure,
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 24),
        Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
        const SizedBox(height: 12),
        Text(l10n.transferFailedTitle, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 32),
        if (rejection == null)
          FilledButton(
            key: AppKeys.transferRetryButton,
            onPressed: cubit.confirm,
            child: Text(l10n.retry),
          ),
        const SizedBox(height: 12),
        OutlinedButton(
          key: AppKeys.transferEditButton,
          onPressed: cubit.edit,
          child: Text(l10n.editButton),
        ),
      ],
    );
  }
}
