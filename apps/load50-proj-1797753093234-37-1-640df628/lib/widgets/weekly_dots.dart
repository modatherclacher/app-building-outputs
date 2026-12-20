import 'package:flutter/material.dart';

import '../models/day_utils.dart';
import '../models/habit.dart';
import '../state/habit_controller.dart';

class WeeklyDots extends StatelessWidget {
  const WeeklyDots({
    super.key,
    required this.controller,
    required this.habit,
    this.showLabels = false,
  });

  final HabitController controller;
  final Habit habit;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = controller.lastSevenDays;
    final completed = days
        .where((day) => habit.completions.contains(dayKey(day.date)))
        .length;

    return Semantics(
      label: 'Completed $completed of the last 7 days',
      child: Row(
        children: <Widget>[
          for (final day in days)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (showLabels) ...<Widget>[
                    Text(
                      weekdayNarrow(day.date),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                  ],
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: habit.completions.contains(dayKey(day.date))
                          ? habit.color
                          : scheme.surfaceContainerHighest,
                      border: Border.all(
                        color: habit.completions.contains(dayKey(day.date))
                            ? habit.color
                            : scheme.outlineVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
