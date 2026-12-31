import 'package:flutter/material.dart';

/// Calm scholarly Tamil reading palette (terracotta ink on warm palm-leaf surfaces).
class AppTheme {
  static const Color _seed = Color(0xFF7B2D26); // Classical manuscript maroon/terracotta
  static const Color _accentGold = Color(0xFF8C6239);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      secondary: _accentGold,
      brightness: Brightness.light,
      surface: const Color(0xFFFAF6EE),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFFAF6EE),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFFAF6EE),
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontWeight: FontWeight.w700, height: 1.35),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, height: 1.35),
        titleMedium: TextStyle(fontWeight: FontWeight.w600, height: 1.4),
        bodyLarge: TextStyle(fontSize: 16, height: 1.65),
        bodyMedium: TextStyle(fontSize: 15, height: 1.6),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      secondary: _accentGold,
      brightness: Brightness.dark,
      surface: const Color(0xFF1A1715),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF1A1715),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF1A1715),
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF24201D),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontWeight: FontWeight.w700, height: 1.35),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, height: 1.35),
        titleMedium: TextStyle(fontWeight: FontWeight.w600, height: 1.4),
        bodyLarge: TextStyle(fontSize: 16, height: 1.65),
        bodyMedium: TextStyle(fontSize: 15, height: 1.6),
      ),
    );
  }
}
