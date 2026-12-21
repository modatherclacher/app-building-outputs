import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';
import 'habit_visuals.dart';

/// A daily checklist card that toggles a habit when tapped.
class TodayHabitTile extends StatelessWidget {
  const TodayHabitTile({
    super.key,
    required this.habit,
    required this.today,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = HabitSemanticColors.of(context);
    final done = habit.isCompletedOn(today);
    final streak = habit.currentStreak(today);
    final radius = BorderRadius.circular(20);
    final background = done
        ? Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.10),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;
    final borderColor = done
        ? scheme.primary.withValues(alpha: 0.40)
        : scheme.outlineVariant.withValues(alpha: 0.60);
    final streakDescription = streak > 0
        ? '$streak day${streak == 1 ? '' : 's'} streak'
        : 'no streak yet';

    return Semantics(
      button: true,
      checked: done,
      label:
          '${habit.name}. ${done ? 'Done' : 'Not done'} today. $streakDescription.',
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
            child: Row(
              children: [
                CategoryBadge(category: habit.category),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: done
                              ? scheme.onSurface.withValues(alpha: 0.78)
                              : scheme.onSurface,
                          height: 1.25,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            streak > 0
                                ? Icons.local_fire_department_rounded
                                : Icons.local_fire_department_outlined,
                            size: 16,
                            color: streak > 0
                                ? semantic.streak
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              streak > 0
                                  ? '$streak day${streak == 1 ? '' : 's'} streak'
                                  : 'Start a streak today',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: streak > 0
                                    ? semantic.streak
                                    : scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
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
                  curve: Curves.easeOutCubic,
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? scheme.primary : Colors.transparent,
                    border: done
                        ? null
                        : Border.all(color: scheme.outline, width: 2),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: animation,
                      child: child,
                    ),
                    child: done
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey('done'),
                            color: scheme.onPrimary,
                            size: 20,
                          )
                        : const SizedBox.shrink(key: ValueKey('not-done')),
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
