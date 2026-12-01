import 'package:flutter/material.dart';

/// Fictional BankingLab branding: deep navy + teal.
abstract final class AppTheme {
  static const navy = Color(0xFF0B2545);
  static const teal = Color(0xFF13A89E);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: teal,
      brightness: brightness,
      primary: isDark ? teal : navy,
      secondary: teal,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: isDark ? const Color(0xFF0E1621) : const Color(0xFFF4F6FA),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? const Color(0xFF0E1621) : const Color(0xFFF4F6FA),
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  /// Gradient used on balance cards.
  static const cardGradient = LinearGradient(
    colors: [navy, Color(0xFF0E6E73)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
