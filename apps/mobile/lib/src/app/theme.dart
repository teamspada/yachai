import 'package:flutter/material.dart';

/// Colors and shapes from `.local/yachai_design_document.md`.
class YachaiColors {
  static const primary = Color(0xFF00B4D8);
  static const secondary = Color(0xFFFF7F50);
  static const tertiary = Color(0xFFFFC300);
  static const background = Color(0xFFFEF9F3);
  static const surface = Color(0xFFFFFFFF);
  static const onPrimary = Color(0xFFFFFFFF);
  static const onBackground = Color(0xFF1A1A1A);
  static const success = Color(0xFF4CAF50);
  static const accent = Color(0xFF9B5DE5);
}

ThemeData buildYachaiTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: YachaiColors.primary,
    primary: YachaiColors.primary,
    secondary: YachaiColors.secondary,
    tertiary: YachaiColors.tertiary,
    surface: YachaiColors.surface,
    onPrimary: YachaiColors.onPrimary,
    onSurface: YachaiColors.onBackground,
    brightness: Brightness.light,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: YachaiColors.background,
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontWeight: FontWeight.w700),
      headlineMedium: TextStyle(fontWeight: FontWeight.w700),
      titleLarge: TextStyle(fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(fontWeight: FontWeight.w500, fontSize: 18, height: 1.6),
      bodyMedium: TextStyle(fontWeight: FontWeight.w500, height: 1.6),
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: YachaiColors.onBackground,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: YachaiColors.surface,
      selectedItemColor: YachaiColors.primary,
      unselectedItemColor: Colors.grey.shade400,
      type: BottomNavigationBarType.fixed,
    ),
    cardTheme: CardThemeData(
      color: YachaiColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: YachaiColors.primary, width: 2),
      ),
      filled: true,
      fillColor: YachaiColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: YachaiColors.primary,
        foregroundColor: YachaiColors.onPrimary,
        shape: const StadiumBorder(),
      ),
    ),
  );
}
