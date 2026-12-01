// @instructor-only
// SOLUTION - Session 7 coverage exercise: SettingsCubit.

import 'package:banking_lab/features/settings/settings_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults to English and light theme', () {
    expect(SettingsCubit().state, const SettingsState());
    expect(const SettingsState().locale, const Locale('en'));
    expect(const SettingsState().themeMode, ThemeMode.light);
  });

  blocTest<SettingsCubit, SettingsState>(
    'toggleLanguage switches en -> ar -> en and keeps the theme',
    build: () => SettingsCubit(const SettingsState(themeMode: ThemeMode.dark)),
    act: (cubit) => cubit
      ..toggleLanguage()
      ..toggleLanguage(),
    expect: () => const [
      SettingsState(locale: Locale('ar'), themeMode: ThemeMode.dark),
      SettingsState(locale: Locale('en'), themeMode: ThemeMode.dark),
    ],
  );

  blocTest<SettingsCubit, SettingsState>(
    'toggleTheme switches light -> dark and keeps the language',
    build: () => SettingsCubit(const SettingsState(locale: Locale('ar'))),
    act: (cubit) => cubit.toggleTheme(),
    expect: () => const [SettingsState(locale: Locale('ar'), themeMode: ThemeMode.dark)],
  );
}
