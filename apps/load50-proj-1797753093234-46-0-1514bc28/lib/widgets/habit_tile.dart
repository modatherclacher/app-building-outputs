import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../theme.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.onTap,
  });

  final Habit habit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitStore store = HabitScope.of(context);
    final bool done = habit.isCompleted(DateTime.now());
    final int streak = store.currentStreak(habit);
    final Color accent = HabitPalette.accent(habit.color, theme.brightness);
    final Color onAccent = HabitPalette.onAccent(accent);

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. ${done ? 'Done today' : 'Not done today'}. '
          '$streak day streak.',
      child: Card(
        color: done
            ? Color.alphaBlend(
                accent.withValues(alpha: 0.10),
                scheme.surfaceContainerLow,
              )
            : scheme.surfaceContainerLow,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: done ? 0.22 : 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color:
                              done ? scheme.onSurfaceVariant : scheme.onSurface,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            done
                                ? Icons.check_circle_rounded
                                : streak > 0
                                    ? Icons.local_fire_department_rounded
                                    : Icons.radio_button_unchecked,
                            size: 16,
                            color: done
                                ? context.semanticColors.success
                                : streak > 0
                                    ? scheme.tertiary
                                    : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              done
                                  ? 'Done today'
                                  : streak > 0
                                      ? '$streak day streak'
                                      : 'Start your streak',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? accent : Colors.transparent,
                    border: Border.all(
                      color: done ? accent : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: done
                      ? Icon(Icons.check_rounded, size: 22, color: onAccent)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
