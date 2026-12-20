import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import 'streak_pill.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.completed,
    required this.streak,
    required this.onToggle,
    this.onEdit,
  });

  final Habit habit;
  final bool completed;
  final int streak;
  final VoidCallback onToggle;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = Color.alphaBlend(
      habit.color.withValues(alpha: 0.16),
      scheme.surfaceContainerLow,
    );

    return Semantics(
      button: true,
      checked: completed,
      label: '${habit.name}, ${completed ? "done" : "not done"}',
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onToggle();
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(16),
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          StreakPill(days: streak),
                          if (habit.cue.isNotEmpty)
                            Text(
                              habit.cue,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: completed ? habit.color : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: completed ? habit.color : scheme.outline,
                      width: 2,
                    ),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(scale: animation, child: child);
                    },
                    child: completed
                        ? const Icon(
                            Icons.check_rounded,
                            key: ValueKey<bool>(true),
                            color: Colors.white,
                            size: 27,
                          )
                        : const SizedBox.shrink(
                            key: ValueKey<bool>(false),
                          ),
                  ),
                ),
                if (onEdit != null) ...<Widget>[
                  const SizedBox(width: 2),
                  IconButton(
                    onPressed: onEdit,
                    tooltip: 'Edit habit',
                    icon: const Icon(Icons.more_vert_rounded),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
