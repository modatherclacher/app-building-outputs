import 'package:flutter/material.dart';

class HabitCheckTile extends StatelessWidget {
  const HabitCheckTile({
    super.key,
    required this.emoji,
    required this.name,
    required this.done,
    required this.streak,
    required this.onTap,
  });

  final String emoji;
  final String name;
  final bool done;
  final int streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color background =
        done ? scheme.primaryContainer : scheme.surfaceContainerHigh;
    final Color titleColor =
        done ? scheme.onPrimaryContainer : scheme.onSurface;
    final Color subtitleColor =
        done ? scheme.onPrimaryContainer.withValues(alpha: 0.78) : scheme.onSurfaceVariant;

    final String subtitle;
    if (done) {
      subtitle = 'Done today';
    } else if (streak > 0) {
      subtitle = streak == 1 ? '1 day streak' : '$streak day streak';
    } else {
      subtitle = 'Ready when you are';
    }

    return Semantics(
      button: true,
      checked: done,
      label: '$name, $subtitle',
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? scheme.surface.withValues(alpha: 0.72)
                        : scheme.surfaceContainerHighest,
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 22)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: titleColor,
                          fontWeight: FontWeight.w600,
                          decoration:
                              done ? TextDecoration.lineThrough : null,
                          decorationColor: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  done
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 28,
                  color: done ? scheme.primary : scheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
