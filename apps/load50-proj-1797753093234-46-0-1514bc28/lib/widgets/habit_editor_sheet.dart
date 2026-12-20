import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../state/habit_store.dart';
import '../theme.dart';

Future<void> showHabitEditorSheet(BuildContext context, {Habit? habit}) {
  final HabitStore store = HabitScope.of(context);
  final ColorScheme scheme = Theme.of(context).colorScheme;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (BuildContext sheetContext) {
      final MediaQueryData media = MediaQuery.of(sheetContext);

      return Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.88,
          minChildSize: 0.6,
          maxChildSize: 0.96,
          snap: true,
          snapSizes: const <double>[0.88],
          builder: (
            BuildContext context,
            ScrollController scrollController,
          ) {
            return _HabitEditorSheet(
              store: store,
              habit: habit,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );
}

class _QuickPick {
  const _QuickPick(this.label, this.emoji, this.color);

  final String label;
  final String emoji;
  final Color color;
}

const List<_QuickPick> _quickPicks = <_QuickPick>[
  _QuickPick('Drink water', '💧', Color(0xFF1565C0)),
  _QuickPick('Read 20 minutes', '📖', Color(0xFF6A4CB4)),
  _QuickPick('Morning walk', '🚶', Color(0xFF2E7D32)),
  _QuickPick('Meditate', '🧘', Color(0xFFB25800)),
  _QuickPick('Sleep by 11', '🌙', Color(0xFF3949AB)),
  _QuickPick('Eat a vegetable', '🥗', Color(0xFF00796B)),
];

const List<String> _emojiChoices = <String>[
  '💧',
  '📖',
  '🚶',
  '🧘',
  '🌙',
  '🥗',
  '✍️',
  '🎯',
  '🎸',
  '🧹',
  '💊',
  '🌱',
];

class _HabitEditorSheet extends StatefulWidget {
  const _HabitEditorSheet({
    required this.store,
    required this.habit,
    required this.scrollController,
  });

  final HabitStore store;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<_HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<_HabitEditorSheet> {
  late final TextEditingController _nameController =
      TextEditingController(text: widget.habit?.name ?? '');
  late String _emoji = widget.habit?.emoji ?? _emojiChoices.first;
  late Color _color = widget.habit?.color ?? HabitPalette.colors.first;
  String? _error;

  bool get _isEditing => widget.habit != null;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give your habit a short name.');
      return;
    }

    HapticFeedback.mediumImpact();
    if (_isEditing) {
      widget.store.updateHabit(
        widget.habit!,
        name: name,
        emoji: _emoji,
        color: _color,
      );
    } else {
      widget.store.addHabit(name: name, emoji: _emoji, color: _color);
    }
    Navigator.of(context).pop();
  }

  void _delete() {
    final Habit habit = widget.habit!;
    final HabitStore store = widget.store;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final int index = store.removeHabit(habit);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
    if (index < 0) {
      return;
    }
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        persist: false,
        content: Text('${habit.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.insertHabit(habit, index),
        ),
      ),
    );
  }

  void _applyQuickPick(_QuickPick pick) {
    setState(() {
      _nameController.text = pick.label;
      _nameController.selection = TextSelection.collapsed(
        offset: _nameController.text.length,
      );
      _emoji = pick.emoji;
      _color = pick.color;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit habit' : 'New habit',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                onChanged: (_) {
                  if (_error != null) {
                    setState(() => _error = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Read 20 minutes',
                  errorText: _error,
                  prefixIcon: const Icon(Icons.edit_outlined),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Quick picks',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickPicks.map((_QuickPick pick) {
                  return ActionChip(
                    avatar: Text(pick.emoji),
                    label: Text(pick.label),
                    onPressed: () => _applyQuickPick(pick),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Text(
                'Pick an icon',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _emojiChoices.map((String emoji) {
                  final bool selected = emoji == _emoji;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() => _emoji = emoji),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? scheme.primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 22)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Text(
                'Color',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: HabitPalette.colors.map((Color color) {
                  final bool selected = color.toARGB32() == _color.toARGB32();
                  return InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() => _color = color),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? scheme.onSurface
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: selected
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: HabitPalette.onAccent(color),
                                )
                              : null,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: Icon(
                    _isEditing ? Icons.check_rounded : Icons.add_rounded,
                  ),
                  label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                ),
              ),
              if (_isEditing) ...<Widget>[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Delete habit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: scheme.error,
                      side: BorderSide(
                        color: scheme.error.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
