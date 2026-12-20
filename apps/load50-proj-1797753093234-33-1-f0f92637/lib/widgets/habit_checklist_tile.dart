import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';
import '../utils/dates.dart';
import 'emoji_bubble.dart';

class HabitChecklistTile extends StatelessWidget {
  const HabitChecklistTile({
    super.key,
    required this.habit,
    required this.date,
    required this.today,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime date;
  final DateTime today;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitColors habitColors = context.habitColors;
    final bool done = habit.isCompletedOn(date);
    final int streak = habit.currentStreak(today);
    final String streakText =
        streak == 0 ? 'Start a streak' : '${streakLabel(streak)} streak';

    return Semantics(
      button: true,
      toggled: done,
      label: '${habit.name}. $streakText.',
      onTap: onToggle,
      excludeSemantics: true,
      child: Card(
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(
              children: <Widget>[
                EmojiBubble(emoji: habit.emoji, color: habit.color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color:
                              done ? scheme.onSurfaceVariant : scheme.onSurface,
                          decoration: done
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationColor: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          _MetaLabel(
                            icon: Icons.local_fire_department_rounded,
                            iconColor: streak > 0
                                ? habitColors.flame
                                : scheme.onSurfaceVariant,
                            text: streakText,
                            textColor: scheme.onSurfaceVariant,
                          ),
                          if (done)
                            _MetaLabel(
                              icon: Icons.check_circle_rounded,
                              iconColor: habitColors.success,
                              text: 'Done',
                              textColor: habitColors.success,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOut,
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: done ? scheme.primary : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: done ? scheme.primary : scheme.outline,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: AnimatedOpacity(
                          opacity: done ? 1 : 0,
                          duration: const Duration(milliseconds: 140),
                          child: Icon(
                            Icons.check_rounded,
                            size: 20,
                            color: scheme.onPrimary,
                          ),
                        ),
                      ),
                    ),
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

class _MetaLabel extends StatelessWidget {
  const _MetaLabel({
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.textColor,
  });

  final IconData icon;
  final Color iconColor;
  final String text;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 4),
        Text(
          text,
          style: theme.textTheme.labelMedium?.copyWith(color: textColor),
        ),
      ],
    );
  }
}
