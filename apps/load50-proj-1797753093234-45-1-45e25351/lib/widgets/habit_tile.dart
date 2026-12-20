import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/habit.dart';

enum _HabitMenuAction { edit, delete }

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.onToggle,
    this.onEdit,
    this.onDelete,
    this.showMenu = false,
  });

  final Habit habit;
  final VoidCallback onToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showMenu;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = habit.isCompletedOn(DateTime.now());
    final int streak = habit.currentStreak();
    final Color tint = habitTint(context, habit.color);
    final String subtitle;
    if (done) {
      subtitle = streak > 1 ? 'Completed today, $streak day streak' : 'Completed today';
    } else if (streak > 0) {
      subtitle = '$streak day streak, keep it going';
    } else {
      subtitle = 'Ready for the first check';
    }

    return Semantics(
      button: true,
      checked: done,
      label: '${habit.name}. ${done ? 'Completed' : 'Not completed'} today.',
      child: Material(
        color: done ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: tint.withValues(alpha: done ? 0.24 : 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(habit.icon, color: tint, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: (theme.textTheme.titleMedium ??
                                const TextStyle())
                            .copyWith(
                          fontWeight: FontWeight.w600,
                          color: done
                              ? scheme.onSurfaceVariant
                              : scheme.onSurface,
                          decoration:
                              done ? TextDecoration.lineThrough : null,
                          decorationColor: scheme.onSurfaceVariant,
                        ),
                        child: Text(
                          habit.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            done
                                ? Icons.check_circle_rounded
                                : Icons.local_fire_department_outlined,
                            size: 16,
                            color: done
                                ? appColorsOf(context).success
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? scheme.primary : Colors.transparent,
                        border: Border.all(
                          color: done ? scheme.primary : scheme.outlineVariant,
                          width: 2,
                        ),
                      ),
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 160),
                        opacity: done ? 1 : 0,
                        child: Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                    if (showMenu && (onEdit != null || onDelete != null)) ...<Widget>[
                      const SizedBox(width: 4),
                      PopupMenuButton<_HabitMenuAction>(
                        tooltip: 'Habit options',
                        icon: const Icon(Icons.more_vert_rounded),
                        onSelected: (_HabitMenuAction action) {
                          switch (action) {
                            case _HabitMenuAction.edit:
                              onEdit?.call();
                              break;
                            case _HabitMenuAction.delete:
                              onDelete?.call();
                              break;
                          }
                        },
                        itemBuilder: (BuildContext context) =>
                            <PopupMenuEntry<_HabitMenuAction>>[
                          if (onEdit != null)
                            const PopupMenuItem<_HabitMenuAction>(
                              value: _HabitMenuAction.edit,
                              child: ListTile(
                                leading: Icon(Icons.edit_outlined),
                                title: Text('Edit habit'),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          if (onDelete != null)
                            const PopupMenuItem<_HabitMenuAction>(
                              value: _HabitMenuAction.delete,
                              child: ListTile(
                                leading: Icon(Icons.delete_outline_rounded),
                                title: Text('Delete habit'),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
