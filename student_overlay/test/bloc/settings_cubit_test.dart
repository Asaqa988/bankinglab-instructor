// Session 7 coverage exercise.
//
//   flutter test --coverage
//   dart run tool/coverage.dart
//
// The report lists the files below 80%. SettingsCubit is one of them.
// Write the tests below, re-run the two commands and watch the number move.

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults to English and light theme', () {
    // TODO
  }, skip: true);

  test('toggleLanguage switches en -> ar -> en and keeps the theme', () {
    // TODO: use blocTest from package:bloc_test
  }, skip: true);

  test('toggleTheme switches light -> dark and keeps the language', () {
    // TODO
  }, skip: true);
}
