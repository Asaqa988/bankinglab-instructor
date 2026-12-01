import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsState extends Equatable {
  const SettingsState({this.locale = const Locale('en'), this.themeMode = ThemeMode.light});

  final Locale locale;
  final ThemeMode themeMode;

  @override
  List<Object?> get props => [locale, themeMode];
}

/// Language (English / Arabic) and theme (light / dark).
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit([super.initialState = const SettingsState()]);

  void toggleLanguage() => emit(SettingsState(
        locale: state.locale.languageCode == 'en' ? const Locale('ar') : const Locale('en'),
        themeMode: state.themeMode,
      ));

  void toggleTheme() => emit(SettingsState(
        locale: state.locale,
        themeMode: state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
      ));
}
