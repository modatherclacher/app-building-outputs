import 'package:flutter/material.dart';

class CoverPalette {
  const CoverPalette({
    required this.start,
    required this.end,
    required this.accent,
  });

  final Color start;
  final Color end;
  final Color accent;
}

const List<CoverPalette> coverPalettes = [
  CoverPalette(
    start: Color(0xFF063D2E),
    end: Color(0xFF1E9E74),
    accent: Color(0xFFF2D58B),
  ),
  CoverPalette(
    start: Color(0xFF4A0B1C),
    end: Color(0xFFB3243E),
    accent: Color(0xFFF6D6A8),
  ),
  CoverPalette(
    start: Color(0xFF0B1F4A),
    end: Color(0xFF2F6FD0),
    accent: Color(0xFFF4D999),
  ),
  CoverPalette(
    start: Color(0xFF5C3200),
    end: Color(0xFFD98E1F),
    accent: Color(0xFFFFE9B0),
  ),
  CoverPalette(
    start: Color(0xFF2B1250),
    end: Color(0xFF7B3FC4),
    accent: Color(0xFFF5D98E),
  ),
  CoverPalette(
    start: Color(0xFF07343A),
    end: Color(0xFF159A9C),
    accent: Color(0xFFF7D98D),
  ),
  CoverPalette(
    start: Color(0xFF5A1233),
    end: Color(0xFFD4527E),
    accent: Color(0xFFFFE0C2),
  ),
  CoverPalette(
    start: Color(0xFF141A54),
    end: Color(0xFF4B58D6),
    accent: Color(0xFFF6D887),
  ),
  CoverPalette(
    start: Color(0xFF4D2410),
    end: Color(0xFFC4682B),
    accent: Color(0xFFFFE2B0),
  ),
  CoverPalette(
    start: Color(0xFF2D3A12),
    end: Color(0xFF7D9630),
    accent: Color(0xFFFFF0B8),
  ),
  CoverPalette(
    start: Color(0xFF0B1220),
    end: Color(0xFF3A4F80),
    accent: Color(0xFFF0CF86),
  ),
  CoverPalette(
    start: Color(0xFF430A2B),
    end: Color(0xFFA31F5B),
    accent: Color(0xFFFFD1B8),
  ),
];

CoverPalette paletteFor(int index) =>
    coverPalettes[index.abs() % coverPalettes.length];

class AppTheme {
  static const Color gold = Color(0xFFD9B56A);
  static const Color goldDeep = Color(0xFFB08A3E);

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
    );
    final scheme = ColorScheme.fromSeed(
      seedColor: gold,
      brightness: Brightness.dark,
    ).copyWith(
      primary: gold,
      onPrimary: const Color(0xFF221806),
      primaryContainer: const Color(0xFF3D2E13),
      onPrimaryContainer: const Color(0xFFF8E5BB),
      secondary: const Color(0xFF86D4C0),
      onSecondary: const Color(0xFF06382E),
      secondaryContainer: const Color(0xFF123F36),
      onSecondaryContainer: const Color(0xFFC2F3E7),
      tertiary: const Color(0xFFE8B7A0),
      onTertiary: const Color(0xFF47201A),
      tertiaryContainer: const Color(0xFF4A2A22),
      onTertiaryContainer: const Color(0xFFFFDBCC),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF93000A),
      onErrorContainer: const Color(0xFFFFDAD6),
      surface: const Color(0xFF0B0A0D),
      onSurface: const Color(0xFFF3EEE5),
      onSurfaceVariant: const Color(0xFFBDB4A7),
      surfaceContainerLowest: const Color(0xFF060608),
      surfaceContainerLow: const Color(0xFF101013),
      surfaceContainer: const Color(0xFF151419),
      surfaceContainerHigh: const Color(0xFF1D1B21),
      surfaceContainerHighest: const Color(0xFF26242B),
      outline: const Color(0xFF948C82),
      outlineVariant: const Color(0xFF3A3640),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: const Color(0xFFF3EEE5),
      onInverseSurface: const Color(0xFF1C1A17),
      inversePrimary: const Color(0xFF7A5A1E),
    );
    return _build(
      base: base,
      scheme: scheme,
      scaffold: Colors.black,
      appBar: Colors.black,
      navBar: const Color(0xFF0C0B0F),
      navSelected: gold,
      inputFill: const Color(0xFF17161B),
      sheet: const Color(0xFF151419),
      dialog: const Color(0xFF1D1B21),
    );
  }

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
    );
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF8A6421),
      brightness: Brightness.light,
    ).copyWith(
      primary: const Color(0xFF7A5A1E),
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFF7E3B8),
      onPrimaryContainer: const Color(0xFF2A1D04),
      secondary: const Color(0xFF1F6B5C),
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFC2F0E3),
      onSecondaryContainer: const Color(0xFF07352C),
      tertiary: const Color(0xFF8A4B34),
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFFFDBCF),
      onTertiaryContainer: const Color(0xFF3A1308),
      error: const Color(0xFFBA1A1A),
      onError: Colors.white,
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF410002),
      surface: const Color(0xFFFFFDF8),
      onSurface: const Color(0xFF241E16),
      onSurfaceVariant: const Color(0xFF5E5548),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFFBF6EC),
      surfaceContainer: const Color(0xFFF5EEE1),
      surfaceContainerHigh: const Color(0xFFEFE6D7),
      surfaceContainerHighest: const Color(0xFFE8DDCB),
      outline: const Color(0xFF847A6C),
      outlineVariant: const Color(0xFFD8CEC0),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: const Color(0xFF352F27),
      onInverseSurface: const Color(0xFFF8EFE3),
      inversePrimary: const Color(0xFFE7C57E),
    );
    return _build(
      base: base,
      scheme: scheme,
      scaffold: const Color(0xFFFAF5EB),
      appBar: const Color(0xFFFAF5EB),
      navBar: const Color(0xFFFFFDF8),
      navSelected: const Color(0xFF7A5A1E),
      inputFill: const Color(0xFFF3EBDD),
      sheet: const Color(0xFFFBF6EC),
      dialog: const Color(0xFFFFFDF8),
    );
  }

  static ThemeData _build({
    required ThemeData base,
    required ColorScheme scheme,
    required Color scaffold,
    required Color appBar,
    required Color navBar,
    required Color navSelected,
    required Color inputFill,
    required Color sheet,
    required Color dialog,
  }) {
    final textTheme = _textTheme(base.textTheme, scheme);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      canvasColor: scaffold,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: appBar,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 21),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBar,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 72,
        indicatorColor: navSelected.withValues(alpha: 0.18),
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            height: 1.2,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: selected ? navSelected : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? navSelected : scheme.onSurfaceVariant,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: BorderSide(color: scheme.outlineVariant),
          foregroundColor: scheme.onSurface,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          foregroundColor: scheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: scheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 1.4),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primary.withValues(alpha: 0.24),
        disabledColor: scheme.surfaceContainer,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
        showCheckmark: false,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        labelStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: dialog,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 19),
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: sheet,
        modalBackgroundColor: sheet,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(
          color: scheme.onInverseSurface,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.all(16),
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        thickness: 1,
        space: 1,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.outlineVariant.withValues(alpha: 0.6),
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.16),
        trackHeight: 4,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.outlineVariant.withValues(alpha: 0.45),
        linearMinHeight: 6,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        unselectedLabelStyle:
            const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base, ColorScheme scheme) {
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w900,
        color: scheme.onSurface,
        height: 1.25,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w900,
        color: scheme.onSurface,
        height: 1.3,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 23,
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
        height: 1.35,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 21,
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
        height: 1.35,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
        height: 1.45,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
        height: 1.45,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 16,
        height: 1.7,
        color: scheme.onSurface,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.65,
        color: scheme.onSurface,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 12.5,
        height: 1.55,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
