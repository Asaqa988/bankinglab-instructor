import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'features/accounts/dashboard_screen.dart';
import 'features/auth/auth_cubit.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/otp_screen.dart';
import 'features/settings/settings_cubit.dart';
import 'l10n/generated/app_localizations.dart';

class BankingLabApp extends StatelessWidget {
  const BankingLabApp({super.key, required this.dependencies, this.initialSettings});

  final AppDependencies dependencies;
  final SettingsState? initialSettings;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: dependencies,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(initialSettings ?? const SettingsState())),
          BlocProvider(create: (_) => AuthCubit(dependencies.authRepository)),
        ],
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, settings) => MaterialApp(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            // Corner banner so a dev/staging build is never mistaken for the real app.
            builder: (context, child) => Banner(
              message: dependencies.config.bannerLabel,
              location: BannerLocation.topStart,
              color: const Color(0xCC0E7C86),
              child: child!,
            ),
            home: const AuthGate(),
          ),
        ),
      ),
    );
  }
}

/// Shows login, OTP or dashboard depending on [AuthState].
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.status == AuthStatus.authenticated &&
          current.status != AuthStatus.authenticated,
      // Signed out (logout or expired session): close any open screens.
      listener: (context, _) => Navigator.of(context).popUntil((route) => route.isFirst),
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) => switch (state.status) {
        AuthStatus.loggedOut || AuthStatus.submitting => const LoginScreen(),
        AuthStatus.otpRequired || AuthStatus.verifying => const OtpScreen(),
        AuthStatus.authenticated => const DashboardScreen(),
      },
    );
  }
}
