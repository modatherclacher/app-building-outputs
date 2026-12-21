import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppPalette.of(context);
    final status = completed ? 'complete' : 'not complete';
    final streakLabel = streak == 1 ? '1 day streak' : '$streak day streak';
    final details =
        streak > 0 ? '${habit.time.label}  ·  $streakLabel' : habit.time.label;

    return Semantics(
      container: true,
      button: true,
      checked: completed,
      label: '${habit.title}, $details, $status',
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: completed
                ? palette.successContainer.withValues(alpha: 0.62)
                : scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: completed
                  ? palette.success.withValues(alpha: 0.42)
                  : scheme.outlineVariant,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                HapticFeedback.selectionClick();
                onToggle();
                if (!completed) {
                  HapticFeedback.mediumImpact();
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                child: Row(
                  children: <Widget>[
                    IconBadge(
                      icon: habit.icon,
                      completed: completed,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            habit.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: scheme.onSurface,
                              decoration:
                                  completed ? TextDecoration.lineThrough : null,
                              decorationColor: scheme.onSurfaceVariant,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: <Widget>[
                              Icon(
                                habit.time.icon,
                                size: 15,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  details,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: completed ? palette.success : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: completed ? palette.success : scheme.outline,
                          width: 2,
                        ),
                      ),
                      child: completed
                          ? Icon(
                              Icons.check_rounded,
                              size: 19,
                              color: palette.onSuccess,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
