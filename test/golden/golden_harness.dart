import 'package:banking_lab/core/theme/app_theme.dart';
import 'package:banking_lab/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The four visual variants every golden is checked in.
enum GoldenVariant {
  enLight(Locale('en'), ThemeMode.light),
  enDark(Locale('en'), ThemeMode.dark),
  arLight(Locale('ar'), ThemeMode.light),
  arDark(Locale('ar'), ThemeMode.dark);

  const GoldenVariant(this.locale, this.themeMode);

  final Locale locale;
  final ThemeMode themeMode;

  /// File-name suffix, e.g. `en_light`.
  String get suffix => '${locale.languageCode}_${themeMode.name}';
}

/// Pumps [child] centred on a fixed-size surface with the app's theme and
/// translations, ready for `matchesGoldenFile`.
Future<void> pumpGolden(
  WidgetTester tester,
  Widget child, {
  required GoldenVariant variant,
  Size surface = const Size(400, 300),
}) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: variant.themeMode,
      locale: variant.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: RepaintBoundary(key: goldenKey, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Key of the boundary that is captured in the golden image.
const goldenKey = Key('golden');
