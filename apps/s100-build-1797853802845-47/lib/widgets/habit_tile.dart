import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../habit_tracker.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onTap,
    required this.trailing,
    this.strikeThrough = true,
    this.semanticsLabel,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onTap;
  final Widget trailing;
  final bool strikeThrough;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = AppTheme.habitAccent(habit.color, theme.brightness);
    final surface = completed
        ? Color.alphaBlend(
            scheme.primaryContainer.withValues(alpha: 0.42),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;

    return Semantics(
      button: true,
      checked: completed,
      label: semanticsLabel ??
          '${habit.name}. ${completed ? 'Completed today.' : 'Not completed today.'}',
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(
                      alpha: theme.brightness == Brightness.dark ? 0.24 : 0.14,
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(habit.icon, color: accent, size: 25),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          decoration: completed && strikeThrough
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: scheme.onSurfaceVariant,
                          color: completed
                              ? scheme.onSurfaceVariant
                              : scheme.onSurface,
                        ),
                      ),
                      if (habit.note.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          habit.note,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 17,
                            color: accent,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              streak == 0
                                  ? 'Start a streak today'
                                  : '$streak day streak',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CompletionMark extends StatelessWidget {
  const CompletionMark({super.key, required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: completed ? scheme.primary : Colors.transparent,
        border: Border.all(
          color: completed ? scheme.primary : scheme.outlineVariant,
          width: 2,
        ),
      ),
      child: Icon(
        Icons.check_rounded,
        size: 27,
        color: completed ? scheme.onPrimary : scheme.outline,
      ),
    );
  }
}
