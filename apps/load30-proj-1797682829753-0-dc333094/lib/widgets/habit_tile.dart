import 'package:flutter/material.dart';

import '../models/habit.dart';
import 'common.dart';

Color _iconColorFor(BuildContext context, Color accent) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark
      ? Color.lerp(accent, Colors.white, 0.35)!
      : Color.lerp(accent, Colors.black, 0.12)!;
}

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.habit,
    required this.today,
    required this.done,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime today;
  final bool done;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = habit.streak(today);
    final iconColor = _iconColorFor(context, habit.color);
    final fill = done
        ? Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.10),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final borderColor = done
        ? scheme.primary.withValues(alpha: 0.50)
        : scheme.outlineVariant.withValues(alpha: 0.70);

    return Semantics(
      button: true,
      checked: done,
      label:
          '${habit.name}, ${done ? 'done' : 'not done'}, ${streakLabel(streak)}',
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor, width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Color.alphaBlend(
                        habit.color.withValues(
                          alpha: theme.brightness == Brightness.dark
                              ? 0.26
                              : 0.14,
                        ),
                        scheme.surfaceContainerLow,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(habit.icon, size: 26, color: iconColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 16,
                              color: streak > 0
                                  ? scheme.tertiary
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                streakLabel(streak),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: done ? scheme.primary : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: done ? scheme.primary : scheme.outline,
                        width: 2,
                      ),
                    ),
                    child: done
                        ? Icon(Icons.check_rounded,
                            size: 20, color: scheme.onPrimary)
                        : null,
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

class HabitManageTile extends StatelessWidget {
  const HabitManageTile({
    super.key,
    required this.habit,
    required this.today,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = habit.streak(today);
    final iconColor = _iconColorFor(context, habit.color);

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Color.alphaBlend(
                    habit.color.withValues(
                      alpha: theme.brightness == Brightness.dark ? 0.26 : 0.14,
                    ),
                    scheme.surfaceContainerLow,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(habit.icon, size: 26, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${streakLabel(streak)}  ·  ${habit.completedDays.length} check-ins',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete ${habit.name}',
                icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
