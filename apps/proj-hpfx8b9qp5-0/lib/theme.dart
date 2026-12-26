import 'package:flutter/material.dart';

import 'models.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.heroStart,
    required this.heroEnd,
    required this.heroOn,
    required this.heroOnMuted,
    required this.heroAccent,
    required this.heroOnAccent,
    required this.readerWarmLight,
    required this.readerWarmDark,
    required this.readerInkWarmLight,
    required this.readerInkWarmDark,
    required this.readerMutedWarmLight,
    required this.readerMutedWarmDark,
    required this.warningSurface,
    required this.onWarningSurface,
  });

  final Color heroStart;
  final Color heroEnd;
  final Color heroOn;
  final Color heroOnMuted;
  final Color heroAccent;
  final Color heroOnAccent;
  final Color readerWarmLight;
  final Color readerWarmDark;
  final Color readerInkWarmLight;
  final Color readerInkWarmDark;
  final Color readerMutedWarmLight;
  final Color readerMutedWarmDark;
  final Color warningSurface;
  final Color onWarningSurface;

  static const AppColors light = AppColors(
    heroStart: Color(0xFF173F35),
    heroEnd: Color(0xFF245E4E),
    heroOn: Color(0xFFFFF8EB),
    heroOnMuted: Color(0xFFC9DED5),
    heroAccent: Color(0xFFF08A63),
    heroOnAccent: Color(0xFF2A0F07),
    readerWarmLight: Color(0xFFF3E9D6),
    readerWarmDark: Color(0xFF171510),
    readerInkWarmLight: Color(0xFF2A241A),
    readerInkWarmDark: Color(0xFFF1E9D8),
    readerMutedWarmLight: Color(0xFF6B5F4C),
    readerMutedWarmDark: Color(0xFFB5AB99),
    warningSurface: Color(0xFFF7E9C9),
    onWarningSurface: Color(0xFF5A3D00),
  );

  static const AppColors dark = AppColors(
    heroStart: Color(0xFF153A31),
    heroEnd: Color(0xFF204C40),
    heroOn: Color(0xFFFFF8EB),
    heroOnMuted: Color(0xFFC9DED5),
    heroAccent: Color(0xFFFF9E7E),
    heroOnAccent: Color(0xFF2A0F07),
    readerWarmLight: Color(0xFFF3E9D6),
    readerWarmDark: Color(0xFF171510),
    readerInkWarmLight: Color(0xFF2A241A),
    readerInkWarmDark: Color(0xFFF1E9D8),
    readerMutedWarmLight: Color(0xFF6B5F4C),
    readerMutedWarmDark: Color(0xFFB5AB99),
    warningSurface: Color(0xFF3B311C),
    onWarningSurface: Color(0xFFF5D891),
  );

  @override
  AppColors copyWith({
    Color? heroStart,
    Color? heroEnd,
    Color? heroOn,
    Color? heroOnMuted,
    Color? heroAccent,
    Color? heroOnAccent,
    Color? readerWarmLight,
    Color? readerWarmDark,
    Color? readerInkWarmLight,
    Color? readerInkWarmDark,
    Color? readerMutedWarmLight,
    Color? readerMutedWarmDark,
    Color? warningSurface,
    Color? onWarningSurface,
  }) {
    return AppColors(
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      heroOn: heroOn ?? this.heroOn,
      heroOnMuted: heroOnMuted ?? this.heroOnMuted,
      heroAccent: heroAccent ?? this.heroAccent,
      heroOnAccent: heroOnAccent ?? this.heroOnAccent,
      readerWarmLight: readerWarmLight ?? this.readerWarmLight,
      readerWarmDark: readerWarmDark ?? this.readerWarmDark,
      readerInkWarmLight: readerInkWarmLight ?? this.readerInkWarmLight,
      readerInkWarmDark: readerInkWarmDark ?? this.readerInkWarmDark,
      readerMutedWarmLight: readerMutedWarmLight ?? this.readerMutedWarmLight,
      readerMutedWarmDark: readerMutedWarmDark ?? this.readerMutedWarmDark,
      warningSurface: warningSurface ?? this.warningSurface,
      onWarningSurface: onWarningSurface ?? this.onWarningSurface,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      heroOn: Color.lerp(heroOn, other.heroOn, t)!,
      heroOnMuted: Color.lerp(heroOnMuted, other.heroOnMuted, t)!,
      heroAccent: Color.lerp(heroAccent, other.heroAccent, t)!,
      heroOnAccent: Color.lerp(heroOnAccent, other.heroOnAccent, t)!,
      readerWarmLight: Color.lerp(readerWarmLight, other.readerWarmLight, t)!,
      readerWarmDark: Color.lerp(readerWarmDark, other.readerWarmDark, t)!,
      readerInkWarmLight: Color.lerp(
        readerInkWarmLight,
        other.readerInkWarmLight,
        t,
      )!,
      readerInkWarmDark: Color.lerp(
        readerInkWarmDark,
        other.readerInkWarmDark,
        t,
      )!,
      readerMutedWarmLight: Color.lerp(
        readerMutedWarmLight,
        other.readerMutedWarmLight,
        t,
      )!,
      readerMutedWarmDark: Color.lerp(
        readerMutedWarmDark,
        other.readerMutedWarmDark,
        t,
      )!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
      onWarningSurface: Color.lerp(
        onWarningSurface,
        other.onWarningSurface,
        t,
      )!,
    );
  }
}

@immutable
class CategoryPalette {
  const CategoryPalette({required this.soft, required this.onSoft});

  final Color soft;
  final Color onSoft;
}

CategoryPalette categoryPalette(NewsCategory category, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  switch (category) {
    case NewsCategory.politics:
      return dark
          ? const CategoryPalette(
              soft: Color(0xFF233D35),
              onSoft: Color(0xFFBFE8DA),
            )
          : const CategoryPalette(
              soft: Color(0xFFDCEBE5),
              onSoft: Color(0xFF0E332A),
            );
    case NewsCategory.economy:
      return dark
          ? const CategoryPalette(
              soft: Color(0xFF3C3320),
              onSoft: Color(0xFFF5D891),
            )
          : const CategoryPalette(
              soft: Color(0xFFF5E8C8),
              onSoft: Color(0xFF4E3806),
            );
    case NewsCategory.tech:
      return dark
          ? const CategoryPalette(
              soft: Color(0xFF1F3448),
              onSoft: Color(0xFFC4DDF7),
            )
          : const CategoryPalette(
              soft: Color(0xFFDFE9F5),
              onSoft: Color(0xFF12314F),
            );
    case NewsCategory.culture:
      return dark
          ? const CategoryPalette(
              soft: Color(0xFF3B2534),
              onSoft: Color(0xFFF0C4DE),
            )
          : const CategoryPalette(
              soft: Color(0xFFF2E1EC),
              onSoft: Color(0xFF4E1F3C),
            );
    case NewsCategory.sport:
      return dark
          ? const CategoryPalette(
              soft: Color(0xFF43261E),
              onSoft: Color(0xFFFFC9B7),
            )
          : const CategoryPalette(
              soft: Color(0xFFFBE3DA),
              onSoft: Color(0xFF5E1B0B),
            );
    case NewsCategory.society:
      return dark
          ? const CategoryPalette(
              soft: Color(0xFF2A3520),
              onSoft: Color(0xFFD5E8B8),
            )
          : const CategoryPalette(
              soft: Color(0xFFE6EDD8),
              onSoft: Color(0xFF2D4317),
            );
  }
}

class AppTheme {
  static const Color _lightPrimary = Color(0xFF1F5A4B);
  static const Color _darkPrimary = Color(0xFF8CD5BE);

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: _lightPrimary,
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFD7EDE5),
      onPrimaryContainer: Color(0xFF0B2E25),
      secondary: Color(0xFFB94427),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFFBE1D8),
      onSecondaryContainer: Color(0xFF3C1005),
      tertiary: Color(0xFF7A5B12),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFF6E7BF),
      onTertiaryContainer: Color(0xFF2C2100),
      error: Color(0xFFB3261E),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFCE1DD),
      onErrorContainer: Color(0xFF410E0B),
      surface: Color(0xFFF7F1E6),
      onSurface: Color(0xFF1B2420),
      onSurfaceVariant: Color(0xFF5E665F),
      surfaceContainerLowest: Color(0xFFFFFCF6),
      surfaceContainerLow: Color(0xFFFBF6EC),
      surfaceContainer: Color(0xFFF0E9DC),
      surfaceContainerHigh: Color(0xFFEAE2D3),
      surfaceContainerHighest: Color(0xFFE4DBCC),
      outline: Color(0xFF8E8678),
      outlineVariant: Color(0xFFDCD3C4),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFF1B2420),
      onInverseSurface: Color(0xFFF7F1E6),
      inversePrimary: Color(0xFF8CD5BE),
      surfaceTint: Color(0xFF1F5A4B),
    );
    return _build(
      scheme: scheme,
      textTheme: _textTheme(scheme),
      extras: AppColors.light,
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _darkPrimary,
      onPrimary: Color(0xFF06382C),
      primaryContainer: Color(0xFF1D4A3E),
      onPrimaryContainer: Color(0xFFB8EFDF),
      secondary: Color(0xFFFF9E7E),
      onSecondary: Color(0xFF4A1608),
      secondaryContainer: Color(0xFF5A2415),
      onSecondaryContainer: Color(0xFFFFD8CC),
      tertiary: Color(0xFFEBC56C),
      onTertiary: Color(0xFF3F2E00),
      tertiaryContainer: Color(0xFF5A450F),
      onTertiaryContainer: Color(0xFFFCE2A3),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF7A1F1B),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF0F1412),
      onSurface: Color(0xFFF4EEE2),
      onSurfaceVariant: Color(0xFFA9B3AA),
      surfaceContainerLowest: Color(0xFF18201C),
      surfaceContainerLow: Color(0xFF1C2521),
      surfaceContainer: Color(0xFF222C27),
      surfaceContainerHigh: Color(0xFF29342F),
      surfaceContainerHighest: Color(0xFF313D37),
      outline: Color(0xFF7E8C84),
      outlineVariant: Color(0xFF34423B),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFFF4EEE2),
      onInverseSurface: Color(0xFF1B2420),
      inversePrimary: Color(0xFF1F5A4B),
      surfaceTint: Color(0xFF8CD5BE),
    );
    return _build(
      scheme: scheme,
      textTheme: _textTheme(scheme),
      extras: AppColors.dark,
    );
  }

  static ThemeData _build({
    required ColorScheme scheme,
    required TextTheme textTheme,
    required AppColors extras,
  }) {
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    );
    final buttonTextStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.35,
      color: scheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[extras],
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 52)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          ),
          shape: WidgetStatePropertyAll(buttonShape),
          textStyle: WidgetStatePropertyAll(buttonTextStyle),
          iconSize: const WidgetStatePropertyAll(20),
          elevation: const WidgetStatePropertyAll(0),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: buttonShape,
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: buttonTextStyle,
          iconSize: 20,
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: buttonShape,
          textStyle: buttonTextStyle.copyWith(fontSize: 14),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.all(12),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        elevation: 0,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
          height: 1.45,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        modalBackgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: Colors.black.withValues(alpha: 0.48),
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: textTheme.labelSmall?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        waitDuration: const Duration(milliseconds: 450),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.secondary,
        linearTrackColor: Colors.transparent,
      ),
    );
  }

  static TextTheme _textTheme(ColorScheme scheme) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 1.25,
        color: scheme.onSurface,
      ),
      displayMedium: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        height: 1.28,
        color: scheme.onSurface,
      ),
      displaySmall: TextStyle(
        fontSize: 27,
        fontWeight: FontWeight.w800,
        height: 1.32,
        color: scheme.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.3,
        color: scheme.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.35,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        height: 1.35,
        color: scheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16.5,
        fontWeight: FontWeight.w700,
        height: 1.45,
        color: scheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        height: 1.45,
        color: scheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.65,
        color: scheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: scheme.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: scheme.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: scheme.onSurfaceVariant,
      ),
      labelSmall: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
