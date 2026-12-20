import 'package:flutter/material.dart';

class HabitColorOption {
  const HabitColorOption({
    required this.key,
    required this.label,
    required this.lightContainer,
    required this.lightOnContainer,
    required this.darkContainer,
    required this.darkOnContainer,
    required this.lightAccent,
    required this.darkAccent,
  });

  final String key;
  final String label;
  final Color lightContainer;
  final Color lightOnContainer;
  final Color darkContainer;
  final Color darkOnContainer;
  final Color lightAccent;
  final Color darkAccent;

  Color container(Brightness brightness) {
    return brightness == Brightness.dark ? darkContainer : lightContainer;
  }

  Color onContainer(Brightness brightness) {
    return brightness == Brightness.dark ? darkOnContainer : lightOnContainer;
  }

  Color accent(Brightness brightness) {
    return brightness == Brightness.dark ? darkAccent : lightAccent;
  }
}

class HabitPalette {
  const HabitPalette._();

  static const List<HabitColorOption> options = [
    HabitColorOption(
      key: 'indigo',
      label: 'Indigo',
      lightContainer: Color(0xFFE2E1FF),
      lightOnContainer: Color(0xFF1A1A66),
      darkContainer: Color(0xFF30317E),
      darkOnContainer: Color(0xFFE2E1FF),
      lightAccent: Color(0xFF4B4DED),
      darkAccent: Color(0xFFB9BAFF),
    ),
    HabitColorOption(
      key: 'teal',
      label: 'Teal',
      lightContainer: Color(0xFFC9F4EE),
      lightOnContainer: Color(0xFF003731),
      darkContainer: Color(0xFF00504A),
      darkOnContainer: Color(0xFFC9F4EE),
      lightAccent: Color(0xFF00796B),
      darkAccent: Color(0xFF6EDDD0),
    ),
    HabitColorOption(
      key: 'green',
      label: 'Green',
      lightContainer: Color(0xFFD4F5D9),
      lightOnContainer: Color(0xFF0B3B1B),
      darkContainer: Color(0xFF1E5631),
      darkOnContainer: Color(0xFFD4F5D9),
      lightAccent: Color(0xFF2E7D32),
      darkAccent: Color(0xFF8ADB9B),
    ),
    HabitColorOption(
      key: 'amber',
      label: 'Amber',
      lightContainer: Color(0xFFFFEBB8),
      lightOnContainer: Color(0xFF4A3500),
      darkContainer: Color(0xFF5C4500),
      darkOnContainer: Color(0xFFFFEBB8),
      lightAccent: Color(0xFF8A6100),
      darkAccent: Color(0xFFF5C451),
    ),
    HabitColorOption(
      key: 'orange',
      label: 'Orange',
      lightContainer: Color(0xFFFFE0CE),
      lightOnContainer: Color(0xFF4E2600),
      darkContainer: Color(0xFF6B3A10),
      darkOnContainer: Color(0xFFFFE0CE),
      lightAccent: Color(0xFFA64B00),
      darkAccent: Color(0xFFFFB784),
    ),
    HabitColorOption(
      key: 'pink',
      label: 'Pink',
      lightContainer: Color(0xFFFFDDE8),
      lightOnContainer: Color(0xFF4F0F2B),
      darkContainer: Color(0xFF6E2445),
      darkOnContainer: Color(0xFFFFDDE8),
      lightAccent: Color(0xFFB03A6B),
      darkAccent: Color(0xFFFFB1CC),
    ),
    HabitColorOption(
      key: 'violet',
      label: 'Violet',
      lightContainer: Color(0xFFEADDFF),
      lightOnContainer: Color(0xFF32145C),
      darkContainer: Color(0xFF4B2B7A),
      darkOnContainer: Color(0xFFEADDFF),
      lightAccent: Color(0xFF6C3FC5),
      darkAccent: Color(0xFFD2B8FF),
    ),
    HabitColorOption(
      key: 'blue',
      label: 'Blue',
      lightContainer: Color(0xFFD6E7FF),
      lightOnContainer: Color(0xFF0B2F5C),
      darkContainer: Color(0xFF17406F),
      darkOnContainer: Color(0xFFD6E7FF),
      lightAccent: Color(0xFF1F63C4),
      darkAccent: Color(0xFFA6CAFF),
    ),
  ];

  static HabitColorOption byIndex(int index) {
    return options[index % options.length];
  }
}

class AppTheme {
  const AppTheme._();

  static const Color seed = Color(0xFF4B4DED);

  static Color success(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF7AE0B0)
        : const Color(0xFF0B6B45);
  }

  static Color successContainer(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF123B2A)
        : const Color(0xFFDDF6E8);
  }

  static Color onSuccessContainer(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFDDF6E8)
        : const Color(0xFF073D27);
  }

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
    );
    final textTheme = base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        height: 1.05,
      ),
      headlineLarge: base.textTheme.headlineLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.1,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        height: 1.15,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.4),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.4),
      bodySmall: base.textTheme.bodySmall?.copyWith(height: 1.35),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      labelMedium: base.textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
        labelStyle: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w600,
        ),
        helperStyle: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        errorStyle: textTheme.bodySmall?.copyWith(
          color: scheme.error,
          fontWeight: FontWeight.w600,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.secondaryContainer,
        checkmarkColor: scheme.onSecondaryContainer,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: textTheme.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? scheme.onSecondaryContainer
                : scheme.onSurfaceVariant;
          }),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        showCheckmark: true,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 80,
        indicatorColor: scheme.secondaryContainer,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
            size: 26,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: scheme.surfaceContainerLow,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
      ),
    );
  }
}
