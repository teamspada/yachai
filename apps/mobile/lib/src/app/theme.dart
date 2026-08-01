import 'package:flutter/material.dart';

import '../shared/models/content_models.dart';

/// Design system "Andean Explorer": colores cálidos, formas pill y Quicksand.
abstract final class YachaiColors {
  static const primary = Color(0xFF00B4D8);
  static const secondary = Color(0xFFFF7F50);
  static const tertiary = Color(0xFFFFC300);
  static const background = Color(0xFFFEF9F3);
  static const surface = Color(0xFFFFFFFF);
  static const textDark = Color(0xFF3E4A3D);
  static const onPrimary = Color(0xFFFFFFFF);
  static const success = Color(0xFF4CAF50);
  static const accent = Color(0xFF9B5DE5);

  /// Rojo andino, usado por el avatar del cóndor.
  static const berry = Color(0xFFB23A3A);
}

ThemeData buildYachaiTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: YachaiColors.primary,
    primary: YachaiColors.primary,
    secondary: YachaiColors.secondary,
    tertiary: YachaiColors.tertiary,
    surface: YachaiColors.background,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Quicksand',
    scaffoldBackgroundColor: YachaiColors.background,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: YachaiColors.textDark,
      displayColor: YachaiColors.textDark,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      foregroundColor: YachaiColors.textDark,
      titleTextStyle: TextStyle(
        fontFamily: 'Quicksand',
        fontWeight: FontWeight.w700,
        fontSize: 20,
        color: YachaiColors.textDark,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 3,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: const StadiumBorder(),
        backgroundColor: YachaiColors.secondary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        textStyle: const TextStyle(
          fontFamily: 'Quicksand',
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        textStyle: const TextStyle(
          fontFamily: 'Quicksand',
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: YachaiColors.surface,
      selectedItemColor: YachaiColors.primary,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
    ),
  );
}

/// Deriva un tema por-mundo a partir del tema base y el [WorldTheme] del JSON.
ThemeData themeForWorld(ThemeData base, WorldTheme worldTheme) {
  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: worldTheme.primaryColor,
      primaryContainer: worldTheme.secondaryColor,
      surface: worldTheme.backgroundColor,
    ),
    scaffoldBackgroundColor: worldTheme.backgroundColor,
  );
}
