import 'package:flutter/material.dart';

ThemeData buildAppTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFFB65B3E),
    brightness: brightness,
  );
  final isDark = brightness == Brightness.dark;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor:
        isDark ? const Color(0xFF171311) : const Color(0xFFFFF8F3),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.5),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
    ),
  );
}

Color categoryColor(String category) {
  switch (category) {
    case 'Breakfast':
      return const Color(0xFFD08B2C);
    case 'Lunch':
      return const Color(0xFF4F8E6B);
    case 'Dinner':
      return const Color(0xFFC15A47);
    case 'Dessert':
      return const Color(0xFF9964B0);
    case 'Snack':
      return const Color(0xFF4B86A8);
    default:
      return const Color(0xFF8A6D5B);
  }
}
