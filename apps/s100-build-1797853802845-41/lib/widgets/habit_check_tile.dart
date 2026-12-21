import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.habit,
    required this.done,
    required this.today,
    required this.onChanged,
  });

  final Habit habit;
  final bool done;
  final DateTime today;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final HabitSemanticColors semantic = HabitSemanticColors.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color iconBackground = Color.alphaBlend(
      habit.accent.withValues(alpha: isDark ? 0.28 : 0.14),
      scheme.surfaceContainerHighest,
    );
    final Color checkColor =
        ThemeData.estimateBrightnessForColor(habit.accent) == Brightness.dark
            ? Colors.white
            : Colors.black;
    final int streak = habit.currentStreak(today);

    return Card(
      child: CheckboxListTile(
        value: done,
        onChanged: (_) => onChanged(),
        controlAffinity: ListTileControlAffinity.trailing,
        activeColor: habit.accent,
        checkColor: checkColor,
        side: BorderSide(color: scheme.outline, width: 2),
        checkboxSemanticLabel:
            done ? 'Mark ${habit.name} as not done' : 'Mark ${habit.name} as done',
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        secondary: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: iconBackground,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
        ),
        title: Text(
          habit.name,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            decoration: done ? TextDecoration.lineThrough : null,
            decorationColor: scheme.onSurfaceVariant,
            color: done ? scheme.onSurfaceVariant : scheme.onSurface,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: done
              ? Row(
                  children: <Widget>[
                    Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: semantic.success,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'Checked off today',
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.onSuccessContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                )
              : Text(
                  streak > 0
                      ? '$streak day${streak == 1 ? '' : 's'} in a row'
                      : 'Ready when you are',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
        ),
      ),
    );
  }
}
