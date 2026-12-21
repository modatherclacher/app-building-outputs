import 'package:flutter/material.dart';

class StreakPill extends StatelessWidget {
  const StreakPill({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool active = days > 0;
    final Color background = active
        ? scheme.secondaryContainer
        : scheme.surfaceContainerHighest;
    final Color foreground = active
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;

    return Semantics(
      label: days == 1 ? '1 day streak' : '$days day streak',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.local_fire_department_rounded,
                size: 16,
                color: active ? scheme.primary : scheme.outline,
              ),
              const SizedBox(width: 4),
              Text(
                '$days',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
