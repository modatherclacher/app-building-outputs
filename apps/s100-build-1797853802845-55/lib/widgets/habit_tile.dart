import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/formatters.dart';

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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = done ? scheme.onPrimaryContainer : scheme.onSurface;
    final secondaryForeground = done
        ? scheme.onPrimaryContainer.withValues(alpha: 0.8)
        : scheme.onSurfaceVariant;
    final streakText = streakLabel(streak, doneToday: done);

    return Semantics(
      button: true,
      toggled: done,
      excludeSemantics: true,
      label: '${habit.name}. $streakText. '
          '${done ? 'Done today' : 'Not done today'}.',
      onTap: onToggle,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: done ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onToggle,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          leading: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: done
                  ? scheme.surface.withValues(alpha: 0.75)
                  : scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
          ),
          title: Text(
            habit.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
              decoration:
                  done ? TextDecoration.lineThrough : TextDecoration.none,
              decorationColor: foreground,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              streakText,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: secondaryForeground,
              ),
            ),
          ),
          trailing: Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 28,
            color: done ? scheme.onPrimaryContainer : scheme.outline,
          ),
        ),
      ),
    );
  }
}
