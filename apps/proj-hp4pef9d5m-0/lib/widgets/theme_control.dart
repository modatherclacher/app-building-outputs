import 'package:flutter/material.dart';

import '../state.dart';
import '../theme.dart';

String themeModeLabel(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.system => 'تلقائي',
    ThemeMode.light => 'فاتح',
    ThemeMode.dark => 'داكن',
  };
}

String themeModeDescription(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.system => 'يتبع إعداد الجهاز',
    ThemeMode.light => 'نهار هادئ',
    ThemeMode.dark => 'ليل مريح للعين',
  };
}

/// Signature control: a tactile three-way appearance switch with a springy
/// sliding thumb. Selected state is conveyed by the raised thumb, bold label
/// and icon, never by color alone.
class ThemeModeControl extends StatelessWidget {
  const ThemeModeControl({super.key, required this.state});

  final AppState state;

  static const List<(ThemeMode, String, IconData)> _options = [
    (ThemeMode.system, 'تلقائي', Icons.brightness_auto_rounded),
    (ThemeMode.light, 'فاتح', Icons.light_mode_rounded),
    (ThemeMode.dark, 'داكن', Icons.dark_mode_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selectedIndex = _options.indexWhere((o) => o.$1 == state.themeMode);
    final duration = state.motion(AppMotion.base);

    return Container(
      height: 56,
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: scheme.outline),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / _options.length;
          return Stack(
            fit: StackFit.expand,
            children: [
              AnimatedAlign(
                duration: duration,
                curve: AppMotion.standard,
                alignment: Alignment(-1 + selectedIndex.toDouble(), 0),
                child: TweenAnimationBuilder<double>(
                  key: ValueKey<int>(selectedIndex),
                  tween: Tween<double>(begin: 0.92, end: 1.0),
                  duration: duration,
                  curve: AppMotion.spring,
                  builder: (context, scale, child) {
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: Container(
                    width: segmentWidth,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(AppRadii.md + 2),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < _options.length; i++)
                    Expanded(
                      child: _ThemeSegment(
                        label: _options[i].$2,
                        icon: _options[i].$3,
                        selected: i == selectedIndex,
                        duration: duration,
                        onTap: () {
                          if (i == selectedIndex) return;
                          state.setThemeMode(_options[i].$1);
                          Haptics.selection(state);
                        },
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ThemeSegment extends StatelessWidget {
  const _ThemeSegment({
    required this.label,
    required this.icon,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = selected ? scheme.onPrimary : scheme.onSurfaceVariant;

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: 'المظهر: $label',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.md + 2),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.md + 2),
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18, color: foreground),
                  const SizedBox(width: AppSpacing.xxs),
                  Flexible(
                    child: AnimatedDefaultTextStyle(
                      duration: duration,
                      curve: AppMotion.standard,
                      style: Theme.of(context).textTheme.labelMedium!.copyWith(
                            color: foreground,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
                          ),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Instant light/dark toggle shown in the Explore header.
class ThemeQuickToggle extends StatelessWidget {
  const ThemeQuickToggle({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nextLabel =
        isDark ? 'التبديل إلى الوضع الفاتح' : 'التبديل إلى الوضع الداكن';
    final duration = state.motion(AppMotion.base);
    void toggle() {
      state.toggleDark(isDark);
      Haptics.selection(state);
    }

    return Tooltip(
      message: nextLabel,
      child: Semantics(
        container: true,
        button: true,
        label: nextLabel,
        onTap: toggle,
        excludeSemantics: true,
        child: Material(
          color: scheme.surfaceContainerHigh,
          shape: CircleBorder(side: BorderSide(color: scheme.outline)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: toggle,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: AnimatedSwitcher(
                  duration: duration,
                  transitionBuilder: (child, animation) {
                    final curved = animation.drive(
                      CurveTween(curve: AppMotion.spring),
                    );
                    return RotationTransition(
                      turns:
                          Tween<double>(begin: 0.75, end: 1.0).animate(curved),
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    key: ValueKey<bool>(isDark),
                    size: 22,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
