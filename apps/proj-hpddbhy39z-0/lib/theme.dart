import 'package:flutter/material.dart';

class CoverPalette {
  const CoverPalette({
    required this.start,
    required this.end,
    required this.accent,
    required this.ink,
  });

  final Color start;
  final Color end;
  final Color accent;
  final Color ink;
}

const List<CoverPalette> coverPalettes = [
  CoverPalette(
    start: Color(0xFF2B1747),
    end: Color(0xFF642B58),
    accent: Color(0xFFF3C56B),
    ink: Color(0xFFFFF4E0),
  ),
  CoverPalette(
    start: Color(0xFF5A2A12),
    end: Color(0xFFB05B24),
    accent: Color(0xFFFFD27A),
    ink: Color(0xFFFFF5E6),
  ),
  CoverPalette(
    start: Color(0xFF10254D),
    end: Color(0xFF24599C),
    accent: Color(0xFFF4CD7A),
    ink: Color(0xFFF8F3EA),
  ),
  CoverPalette(
    start: Color(0xFF0D3A31),
    end: Color(0xFF1E7A65),
    accent: Color(0xFFF7D488),
    ink: Color(0xFFF6F4EA),
  ),
  CoverPalette(
    start: Color(0xFF4C121A),
    end: Color(0xFF982B3B),
    accent: Color(0xFFFFD38B),
    ink: Color(0xFFFFF3EC),
  ),
  CoverPalette(
    start: Color(0xFF4A2B08),
    end: Color(0xFFB16B14),
    accent: Color(0xFFFFE1A1),
    ink: Color(0xFFFFF6E4),
  ),
  CoverPalette(
    start: Color(0xFF0B1638),
    end: Color(0xFF313C86),
    accent: Color(0xFFF5C86E),
    ink: Color(0xFFF7F2EC),
  ),
  CoverPalette(
    start: Color(0xFF3F102A),
    end: Color(0xFF8C3154),
    accent: Color(0xFFFFD1A3),
    ink: Color(0xFFFFF2EE),
  ),
  CoverPalette(
    start: Color(0xFF07353A),
    end: Color(0xFF12717A),
    accent: Color(0xFFF6D081),
    ink: Color(0xFFF4F6F0),
  ),
  CoverPalette(
    start: Color(0xFF1E3018),
    end: Color(0xFF4C702E),
    accent: Color(0xFFF2D289),
    ink: Color(0xFFF7F5E9),
  ),
  CoverPalette(
    start: Color(0xFF1C2836),
    end: Color(0xFF405C7C),
    accent: Color(0xFFF2C879),
    ink: Color(0xFFF5F3EE),
  ),
  CoverPalette(
    start: Color(0xFF3B1E12),
    end: Color(0xFF87452A),
    accent: Color(0xFFF6CE86),
    ink: Color(0xFFFFF4E5),
  ),
  CoverPalette(
    start: Color(0xFF1B2745),
    end: Color(0xFF3E5C8F),
    accent: Color(0xFFF5C96F),
    ink: Color(0xFFF7F3EB),
  ),
];

class AppTheme {
  static const Color gold = Color(0xFFE9B65C);

  static ThemeData dark() {
    final base = ColorScheme.fromSeed(
      seedColor: gold,
      brightness: Brightness.dark,
    );
    final scheme = base.copyWith(
      primary: const Color(0xFFEDBA63),
      onPrimary: const Color(0xFF2B1D00),
      primaryContainer: const Color(0xFF4A3412),
      onPrimaryContainer: const Color(0xFFFFE2A6),
      secondary: const Color(0xFF8ED6C5),
      onSecondary: const Color(0xFF00382F),
      secondaryContainer: const Color(0xFF174D45),
      onSecondaryContainer: const Color(0xFFB6F2E4),
      tertiary: const Color(0xFFF3A8B8),
      onTertiary: const Color(0xFF4E1226),
      tertiaryContainer: const Color(0xFF5D2438),
      onTertiaryContainer: const Color(0xFFFFD9E0),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF93000A),
      onErrorContainer: const Color(0xFFFFDAD6),
      surface: const Color(0xFF0A0A0C),
      onSurface: const Color(0xFFF7F0E4),
      onSurfaceVariant: const Color(0xFFC9C0B0),
      surfaceContainerLowest: const Color(0xFF050506),
      surfaceContainerLow: const Color(0xFF0E0E11),
      surfaceContainer: const Color(0xFF141418),
      surfaceContainerHigh: const Color(0xFF1B1B20),
      surfaceContainerHighest: const Color(0xFF24242A),
      outline: const Color(0xFF5C554B),
      outlineVariant: const Color(0xFF2E2B26),
      inverseSurface: const Color(0xFFF2EBDD),
      onInverseSurface: const Color(0xFF1A1A1C),
      inversePrimary: const Color(0xFF7A5200),
      surfaceTint: Colors.transparent,
      shadow: Colors.black,
      scrim: Colors.black,
    );
    return _build(
      scheme: scheme,
      scaffold: const Color(0xFF050506),
      brightness: Brightness.dark,
    );
  }

  static ThemeData light() {
    final base = ColorScheme.fromSeed(
      seedColor: const Color(0xFF7C560F),
      brightness: Brightness.light,
    );
    final scheme = base.copyWith(
      primary: const Color(0xFF7C560F),
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFFFDEA6),
      onPrimaryContainer: const Color(0xFF2A1B00),
      secondary: const Color(0xFF256B5E),
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFB6F2E4),
      onSecondaryContainer: const Color(0xFF00382F),
      tertiary: const Color(0xFF8A4357),
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFFFD9E0),
      onTertiaryContainer: const Color(0xFF3A0716),
      error: const Color(0xFFBA1A1A),
      onError: Colors.white,
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF410002),
      surface: const Color(0xFFFCF9F3),
      onSurface: const Color(0xFF201A12),
      onSurfaceVariant: const Color(0xFF51483B),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFFAF5EC),
      surfaceContainer: const Color(0xFFF5EFE5),
      surfaceContainerHigh: const Color(0xFFEFE8DD),
      surfaceContainerHighest: const Color(0xFFE8E1D5),
      outline: const Color(0xFF837868),
      outlineVariant: const Color(0xFFD8CEC0),
      inverseSurface: const Color(0xFF352F28),
      onInverseSurface: const Color(0xFFFAF5EC),
      inversePrimary: const Color(0xFFEDBA63),
      surfaceTint: Colors.transparent,
      shadow: Colors.black,
      scrim: Colors.black,
    );
    return _build(
      scheme: scheme,
      scaffold: const Color(0xFFFAF6EE),
      brightness: Brightness.light,
    );
  }

  static ThemeData _build({
    required ColorScheme scheme,
    required Color scaffold,
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;
    final baseText = ThemeData(brightness: brightness).textTheme;
    final textTheme = baseText.copyWith(
      displaySmall: baseText.displaySmall?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        height: 1.15,
      ),
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.2,
      ),
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.25,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        height: 1.3,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.35,
      ),
      titleSmall: baseText.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.4,
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.6,
      ),
      bodyMedium: baseText.bodyMedium?.copyWith(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        height: 1.6,
      ),
      bodySmall: baseText.bodySmall?.copyWith(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      labelLarge: baseText.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final rounded16 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    final rounded20 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarThemeData(
        backgroundColor: scaffold,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: rounded20,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primary,
        disabledColor: scheme.surfaceContainerHigh.withValues(alpha: 0.5),
        checkmarkColor: scheme.onPrimary,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        labelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 18),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: rounded16,
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
          foregroundColor: scheme.onPrimary,
          backgroundColor: scheme.primary,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: rounded16,
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: textTheme.labelLarge,
          foregroundColor: scheme.primary,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: scheme.surfaceContainerLow,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        elevation: 2,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        linearMinHeight: 6,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.14),
        trackHeight: 5,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: textTheme.bodyMedium,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          minimumSize: const WidgetStatePropertyAll(Size(56, 48)),
        ),
      ),
      // Keep surfaces calm and readable; no global elevation tint.
      canvasColor: scheme.surfaceContainerLow,
      disabledColor: scheme.onSurface.withValues(alpha: 0.38),
      hintColor: scheme.onSurfaceVariant,
      focusColor: scheme.primary.withValues(alpha: 0.16),
      hoverColor: scheme.primary.withValues(alpha: 0.08),
      highlightColor: scheme.primary.withValues(alpha: 0.1),
      dividerColor: scheme.outlineVariant,
      shadowColor: isDark ? Colors.black : const Color(0x33000000),
    );
  }
}
