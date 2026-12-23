import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const Color _lightBackground = Color(0xFFFAF8F4);
  static const Color _lightSurfaceLow = Color(0xFFF5F1E9);
  static const Color _lightSurface = Color(0xFFF0EBE2);
  static const Color _lightInk = Color(0xFF27241F);
  static const Color _lightMuted = Color(0xFF6B655C);
  static const Color _lightLine = Color(0xFFE4DED4);
  static const Color _lightAccent = Color(0xFF4F705D);

  static const Color _darkBackground = Color(0xFF151412);
  static const Color _darkSurfaceLow = Color(0xFF1E1C19);
  static const Color _darkSurface = Color(0xFF24221E);
  static const Color _darkInk = Color(0xFFF0ECE4);
  static const Color _darkMuted = Color(0xFFB4ADA1);
  static const Color _darkLine = Color(0xFF34312C);
  static const Color _darkAccent = Color(0xFF9BBFAA);

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = isDark ? _darkScheme() : _lightScheme();
    final baseText =
        ThemeData(
          useMaterial3: true,
          brightness: brightness,
          colorScheme: scheme,
        ).textTheme.apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        );

    final textTheme = baseText.copyWith(
      headlineLarge: baseText.headlineLarge?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0,
      ),
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0,
      ),
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: 0,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontSize: 21,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: 0,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0,
      ),
      titleSmall: baseText.titleSmall?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0,
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.65,
        letterSpacing: 0,
      ),
      bodyMedium: baseText.bodyMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.6,
        letterSpacing: 0,
      ),
      bodySmall: baseText.bodySmall?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.55,
        letterSpacing: 0,
      ),
      labelLarge: baseText.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0,
      ),
      labelMedium: baseText.labelMedium?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.35,
        letterSpacing: 0,
      ),
      labelSmall: baseText.labelSmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0,
      ),
    );

    final radius12 = BorderRadius.circular(12);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      textTheme: textTheme,
      visualDensity: VisualDensity.standard,
      splashColor: scheme.onSurface.withValues(alpha: 0.06),
      highlightColor: scheme.onSurface.withValues(alpha: 0.04),
      hoverColor: scheme.onSurface.withValues(alpha: 0.04),
      focusColor: scheme.primary.withValues(alpha: 0.10),
      dividerColor: scheme.outlineVariant,
      iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 22),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.22),
        selectionHandleColor: scheme.primary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 64,
        titleSpacing: 4,
        foregroundColor: scheme.onSurface,
        iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
        actionsIconTheme: IconThemeData(
          color: scheme.onSurfaceVariant,
          size: 24,
        ),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        hintStyle: textTheme.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.72),
          fontWeight: FontWeight.w400,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: BorderSide(
            color: scheme.primary.withValues(alpha: 0.75),
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: BorderSide(color: scheme.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.10),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
          elevation: 0,
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: radius12),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.onSurfaceVariant,
          minimumSize: const Size(48, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        splashColor: scheme.onPrimary.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(borderRadius: radius12),
        extendedTextStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius12,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
          height: 1.6,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: radius12),
      ),
    );
  }

  static ColorScheme _lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: _lightAccent,
      onPrimary: Color(0xFFFFFCF6),
      primaryContainer: Color(0xFFD9E8DE),
      onPrimaryContainer: Color(0xFF1E3A2D),
      primaryFixed: Color(0xFFD9E8DE),
      primaryFixedDim: Color(0xFFB4CCBD),
      onPrimaryFixed: Color(0xFF10261C),
      onPrimaryFixedVariant: Color(0xFF365544),
      secondary: _lightMuted,
      onSecondary: Color(0xFFFFFCF6),
      secondaryContainer: Color(0xFFEAE4DA),
      onSecondaryContainer: Color(0xFF3B3730),
      secondaryFixed: Color(0xFFEAE4DA),
      secondaryFixedDim: Color(0xFFD6CFC4),
      onSecondaryFixed: Color(0xFF2B2822),
      onSecondaryFixedVariant: Color(0xFF4A453D),
      tertiary: _lightMuted,
      onTertiary: Color(0xFFFFFCF6),
      tertiaryContainer: Color(0xFFEAE4DA),
      onTertiaryContainer: Color(0xFF3B3730),
      error: Color(0xFFA54234),
      onError: Color(0xFFFFF8F5),
      errorContainer: Color(0xFFF8DDD8),
      onErrorContainer: Color(0xFF42100B),
      surface: _lightBackground,
      onSurface: _lightInk,
      surfaceDim: Color(0xFFEDE9E1),
      surfaceBright: _lightBackground,
      surfaceContainerLowest: Color(0xFFFFFDF9),
      surfaceContainerLow: _lightSurfaceLow,
      surfaceContainer: _lightSurface,
      surfaceContainerHigh: Color(0xFFEAE4DA),
      surfaceContainerHighest: Color(0xFFE4DED3),
      onSurfaceVariant: _lightMuted,
      outline: Color(0xFF8A8479),
      outlineVariant: _lightLine,
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFF302D27),
      onInverseSurface: Color(0xFFF6F2EA),
      inversePrimary: Color(0xFFB7D1C0),
      surfaceTint: _lightAccent,
    );
  }

  static ColorScheme _darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: _darkAccent,
      onPrimary: Color(0xFF143023),
      primaryContainer: Color(0xFF2B4A3B),
      onPrimaryContainer: Color(0xFFCFE9DA),
      primaryFixed: Color(0xFFD9E8DE),
      primaryFixedDim: _darkAccent,
      onPrimaryFixed: Color(0xFF0D2418),
      onPrimaryFixedVariant: Color(0xFF234031),
      secondary: Color(0xFFB3ACA0),
      onSecondary: Color(0xFF26231F),
      secondaryContainer: Color(0xFF34312C),
      onSecondaryContainer: Color(0xFFEDE7DD),
      secondaryFixed: Color(0xFFEAE4DA),
      secondaryFixedDim: Color(0xFFCFC8BD),
      onSecondaryFixed: Color(0xFF2B2822),
      onSecondaryFixedVariant: Color(0xFF4A453D),
      tertiary: Color(0xFFB3ACA0),
      onTertiary: Color(0xFF26231F),
      tertiaryContainer: Color(0xFF34312C),
      onTertiaryContainer: Color(0xFFEDE7DD),
      error: Color(0xFFE9A69E),
      onError: Color(0xFF4A120D),
      errorContainer: Color(0xFF5B211B),
      onErrorContainer: Color(0xFFF9DCD7),
      surface: _darkBackground,
      onSurface: _darkInk,
      surfaceDim: _darkBackground,
      surfaceBright: Color(0xFF34312C),
      surfaceContainerLowest: Color(0xFF0F0E0D),
      surfaceContainerLow: _darkSurfaceLow,
      surfaceContainer: _darkSurface,
      surfaceContainerHigh: Color(0xFF2D2A26),
      surfaceContainerHighest: Color(0xFF38342F),
      onSurfaceVariant: _darkMuted,
      outline: Color(0xFF8C8579),
      outlineVariant: _darkLine,
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFFF0ECE4),
      onInverseSurface: Color(0xFF2B2823),
      inversePrimary: _lightAccent,
      surfaceTint: _darkAccent,
    );
  }
}
