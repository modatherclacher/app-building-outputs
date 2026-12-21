import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';

/// Icon color for a habit category, lifted for legibility on dark surfaces.
Color categoryAccent(HabitCategory category, ColorScheme scheme) {
  if (scheme.brightness == Brightness.dark) {
    return Color.lerp(category.color, Colors.white, 0.38)!;
  }
  return category.color;
}

BoxDecoration surfaceCardDecoration(ColorScheme scheme, {double radius = 20}) {
  return BoxDecoration(
    color: scheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
  );
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.category, this.size = 44});

  final HabitCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = categoryAccent(category, scheme);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(
          alpha: scheme.brightness == Brightness.dark ? 0.22 : 0.13,
        ),
        shape: BoxShape.circle,
      ),
      child: Icon(category.icon, size: size * 0.5, color: accent),
    );
  }
}

class CountPill extends StatelessWidget {
  const CountPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          trailing!,
        ],
      ],
    );
  }
}

class StreakText extends StatelessWidget {
  const StreakText({super.key, required this.streak, this.style});

  final int streak;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = HabitSemanticColors.of(context);
    final positive = streak > 0;
    final text = positive
        ? '$streak day${streak == 1 ? '' : 's'} streak'
        : 'Start a streak today';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          positive
              ? Icons.local_fire_department_rounded
              : Icons.local_fire_department_outlined,
          size: 16,
          color: positive ? semantic.streak : scheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: (style ?? theme.textTheme.labelMedium)?.copyWith(
              color: positive ? semantic.streak : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 44, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add_rounded),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
