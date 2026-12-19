import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.habit,
    required this.date,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime date;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = habit.isDone(date);
    final int streak = habit.currentStreak(date);

    final String streakLabel;
    if (streak == 0) {
      streakLabel = 'Start a streak today';
    } else if (streak == 1) {
      streakLabel = '1 day streak';
    } else {
      streakLabel = '$streak day streak';
    }

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}, $streakLabel',
      child: Card(
        color: done ? scheme.primaryContainer : scheme.surfaceContainerLow,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticFeedback.lightImpact();
            onToggle();
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
            child: Row(
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: habit.color.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 24),
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: done
                              ? scheme.onPrimaryContainer
                              : scheme.onSurface,
                          decoration:
                              done ? TextDecoration.lineThrough : null,
                          decorationColor: done
                              ? scheme.onPrimaryContainer
                              : scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        streakLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: done
                              ? scheme.onPrimaryContainer
                                  .withValues(alpha: 0.8)
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Checkbox(
                  value: done,
                  onChanged: (_) {
                    HapticFeedback.selectionClick();
                    onToggle();
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
