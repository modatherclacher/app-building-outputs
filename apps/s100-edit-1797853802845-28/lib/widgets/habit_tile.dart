import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.done,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color fill = AppTheme.accentFill(habit.accent, context);
    final Color onFill = AppTheme.onAccent(habit.accent, context);
    final Color tint = AppTheme.accentTint(habit.accent, context);
    final String streakLabel =
        streak > 0 ? '$streak day streak' : 'Start a streak today';

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}, ${done ? 'done' : 'not done'}, $streakLabel',
      onTap: onToggle,
      child: ExcludeSemantics(
        child: Card(
          color: done
              ? Color.alphaBlend(
                  scheme.primary.withValues(alpha: 0.07),
                  scheme.surfaceContainerHigh,
                )
              : scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: done
                  ? scheme.primary.withValues(alpha: 0.25)
                  : Colors.transparent,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: done
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                            decoration:
                                done ? TextDecoration.lineThrough : null,
                            decorationColor: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          streakLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: done
                                ? AppTheme.success(context)
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                done ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: done ? fill : Colors.transparent,
                      shape: BoxShape.circle,
                      border: done
                          ? null
                          : Border.all(color: scheme.outline, width: 2),
                    ),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: done
                            ? Icon(
                                Icons.check_rounded,
                                key: const ValueKey<String>('done'),
                                size: 26,
                                color: onFill,
                              )
                            : const SizedBox.shrink(
                                key: ValueKey<String>('todo'),
                              ),
                      ),
                    ),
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
