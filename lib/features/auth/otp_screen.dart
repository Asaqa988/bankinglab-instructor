import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/keys.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/messages.dart';
import '../../shared/widgets/app_bar_actions.dart';
import 'auth_cubit.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().verifyOtp(_code.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = context.watch<AuthCubit>().state;
    final verifying = state.status == AuthStatus.verifying;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: AppKeys.otpBackButton,
          tooltip: l10n.backToLogin,
          icon: const BackButtonIcon(),
          onPressed: verifying ? null : context.read<AuthCubit>().cancelOtp,
        ),
        actions: const [AppBarActions()],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.verified_user_outlined, size: 56, color: theme.colorScheme.secondary),
                    const SizedBox(height: 16),
                    Text(l10n.otpTitle, style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    Text(l10n.otpSubtitle(state.challenge?.maskedPhone ?? '')),
                    const SizedBox(height: 24),
                    TextFormField(
                      key: AppKeys.otpField,
                      controller: _code,
                      enabled: !verifying,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.center,
                      maxLength: 6,
                      style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 8),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      autofillHints: const [AutofillHints.oneTimeCode],
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(labelText: l10n.otpLabel, counterText: ''),
                      validator: (v) => (v ?? '').length == 6 ? null : l10n.otpInvalidLength,
                    ),
                    if (state.error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.errorMessage(state.error!),
                        key: AppKeys.otpErrorText,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      key: AppKeys.otpSubmitButton,
                      onPressed: verifying ? null : _submit,
                      child: verifying
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            )
                          : Text(l10n.verifyButton),
                    ),
                    const SizedBox(height: 16),
                    Text(l10n.otpDemoHint, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
