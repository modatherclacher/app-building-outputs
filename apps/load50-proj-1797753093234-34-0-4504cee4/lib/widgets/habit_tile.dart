import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import 'part_badge.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.isDone,
    required this.streak,
    required this.onToggle,
  });

  final Habit habit;
  final bool isDone;
  final int streak;
  final VoidCallback onToggle;

  void _handleTap() {
    HapticFeedback.selectionClick();
    onToggle();
  }

  String get _subtitle {
    final streakLabel = streak == 1 ? '1 day streak' : '$streak day streak';
    if (isDone) {
      return streak > 0 ? 'Done · $streakLabel' : 'Done for today';
    }
    if (streak > 0) {
      return '$streakLabel · Tap to check off';
    }
    return 'Tap to check off';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;

    final titleColor = isDone ? palette.onSuccessContainer : scheme.onSurface;
    final subtitleColor =
        isDone ? palette.onSuccessContainer : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      checked: isDone,
      excludeSemantics: true,
      label: '${habit.name}, ${isDone ? 'done' : 'not done'}, $_subtitle',
      hint: isDone
          ? 'Double tap to mark as not done'
          : 'Double tap to mark as done',
      onTap: _handleTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: isDone ? palette.successContainer : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _handleTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 68),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                child: Row(
                  children: [
                    PartBadge(
                      part: habit.part,
                      icon: habit.icon,
                      size: 46,
                      iconSize: 24,
                      backgroundColor: isDone ? scheme.surface : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            habit.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: titleColor,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: subtitleColor,
                              fontWeight: isDone ? FontWeight.w600 : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color:
                                isDone ? palette.success : Colors.transparent,
                            shape: BoxShape.circle,
                            border: isDone
                                ? null
                                : Border.all(color: scheme.outline, width: 2),
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            transitionBuilder: (child, animation) {
                              return ScaleTransition(
                                scale: animation,
                                child: FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                              );
                            },
                            child: isDone
                                ? Icon(
                                    Icons.check_rounded,
                                    key: const ValueKey('done'),
                                    size: 20,
                                    color: palette.onSuccess,
                                  )
                                : const SizedBox.shrink(
                                    key: ValueKey('not-done'),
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
        ),
      ),
    );
  }
}
