import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import 'emoji_badge.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = habit.isDoneOn(DateTime.now());
    final streak = store.streakFor(habit);

    void toggle() {
      HapticFeedback.lightImpact();
      store.toggleToday(habit);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: done ? scheme.successContainer : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: done ? scheme.success.withValues(alpha: 0.45) : scheme.outlineVariant,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: toggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Row(
              children: [
                EmojiBadge(
                  emoji: habit.emoji,
                  size: 48,
                  highlighted: done,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: theme.textTheme.titleMedium!.copyWith(
                          fontWeight: FontWeight.w600,
                          color: done
                              ? scheme.onSurface.withValues(alpha: 0.72)
                              : scheme.onSurface,
                          decoration:
                              done ? TextDecoration.lineThrough : TextDecoration.none,
                          decorationColor: scheme.onSurface.withValues(alpha: 0.6),
                        ),
                        child: Text(habit.name),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            streak > 0
                                ? Icons.local_fire_department_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 16,
                            color: streak > 0
                                ? scheme.tertiary
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              streak > 0
                                  ? '$streak day streak'
                                  : 'Start a streak today',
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
                const SizedBox(width: 4),
                Checkbox(
                  value: done,
                  onChanged: (_) => toggle(),
                  activeColor: scheme.success,
                  checkColor: scheme.brightness == Brightness.dark
                      ? scheme.onPrimary
                      : Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
