import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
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
    final tone = habit.tone.resolve(theme.brightness);
    final streakLabel = streak == 0
        ? 'Start a streak today'
        : '$streak ${streak == 1 ? 'day' : 'days'} in a row';
    final subtitle = completed
        ? 'Done today · $streakLabel'
        : '$streakLabel · ${habit.scheduleLabel}';
    final foreground = completed ? scheme.onPrimaryContainer : scheme.onSurface;
    final secondary = completed
        ? scheme.onPrimaryContainer.withValues(alpha: 0.8)
        : scheme.onSurfaceVariant;
    return Semantics(
      container: true,
      button: true,
      toggled: completed,
      label:
          '${habit.name}. ${completed ? 'Done today' : 'Not done today'}. $subtitle',
      onTap: () {
        HapticFeedback.selectionClick();
        onToggle();
      },
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color:
              completed ? scheme.primaryContainer : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: completed
                ? scheme.primary.withValues(alpha: 0.45)
                : scheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              HapticFeedback.selectionClick();
              onToggle();
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tone.withValues(
                        alpha:
                            theme.brightness == Brightness.dark ? 0.24 : 0.16,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 24),
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w600,
                            decoration:
                                completed ? TextDecoration.lineThrough : null,
                            decorationColor: secondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: secondary,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Checkbox(
                    value: completed,
                    onChanged: (_) {
                      HapticFeedback.selectionClick();
                      onToggle();
                    },
                    shape: const CircleBorder(),
                    side: BorderSide(
                      color: completed ? scheme.primary : scheme.outline,
                      width: 2,
                    ),
                    visualDensity: VisualDensity.standard,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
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
