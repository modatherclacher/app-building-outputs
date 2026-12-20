import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.habit,
    required this.done,
    required this.streak,
    required this.tint,
    required this.onToggle,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final Color tint;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final String subtitle;
    if (done) {
      subtitle = streak > 0 ? 'Done today, $streak day streak' : 'Done today';
    } else {
      subtitle = streak > 0
          ? '$streak day streak, tap to check off'
          : 'Tap to check off';
    }

    return Semantics(
      button: true,
      toggled: done,
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: tint,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 24),
                  textScaler: TextScaler.noScaling,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color:
                            done ? scheme.onSurfaceVariant : scheme.onSurface,
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: done ? scheme.primary : scheme.onSurfaceVariant,
                        fontWeight: done ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? scheme.primary : Colors.transparent,
                  border: Border.all(
                    color: done ? scheme.primary : scheme.outline,
                    width: 2,
                  ),
                ),
                alignment: Alignment.center,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: child,
                  ),
                  child: done
                      ? Icon(
                          Icons.check_rounded,
                          key: const ValueKey<String>('checked'),
                          size: 24,
                          color: scheme.onPrimary,
                        )
                      : const SizedBox.shrink(
                          key: ValueKey<String>('unchecked'),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
