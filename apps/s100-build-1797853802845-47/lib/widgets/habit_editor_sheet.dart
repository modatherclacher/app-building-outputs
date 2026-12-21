import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_theme.dart';
import '../habit_tracker.dart';

final Map<IconData, String> habitIconOptions = {
  Icons.self_improvement_rounded: 'Mindfulness',
  Icons.menu_book_rounded: 'Reading',
  Icons.water_drop_rounded: 'Hydration',
  Icons.directions_walk_rounded: 'Movement',
  Icons.fitness_center_rounded: 'Workout',
  Icons.brush_rounded: 'Creative',
  Icons.bedtime_rounded: 'Sleep',
  Icons.spa_rounded: 'Self care',
  Icons.edit_note_rounded: 'Journaling',
  Icons.eco_rounded: 'Outdoors',
};

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.note,
    required this.icon,
    required this.color,
  });

  final String name;
  final String note;
  final IconData icon;
  final Color color;
}

class HabitEditorResult {
  const HabitEditorResult.save(this.draft) : delete = false;
  const HabitEditorResult.delete()
      : draft = null,
        delete = true;

  final HabitDraft? draft;
  final bool delete;
}

Future<void> openHabitEditor(BuildContext context, {Habit? habit}) async {
  final tracker = HabitScope.of(context);
  final result = await showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.84,
          minChildSize: 0.56,
          maxChildSize: 0.96,
          snap: true,
          snapSizes: const [0.56, 0.96],
          builder: (context, scrollController) {
            return HabitEditorSheet(
              habit: habit,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );

  if (!context.mounted || result == null) {
    return;
  }

  final messenger = ScaffoldMessenger.of(context);
  if (result.delete && habit != null) {
    tracker.deleteHabit(habit.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Habit deleted')),
      );
    return;
  }

  final draft = result.draft;
  if (draft == null) {
    return;
  }

  if (habit == null) {
    tracker.addHabit(
      name: draft.name,
      note: draft.note,
      icon: draft.icon,
      color: draft.color,
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Habit added')),
      );
  } else {
    tracker.updateHabit(
      habit.id,
      name: draft.name,
      note: draft.note,
      icon: draft.icon,
      color: draft.color,
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Habit updated')),
      );
  }
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.scrollController,
    this.habit,
  });

  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _noteController;
  late IconData _selectedIcon;
  late Color _selectedColor;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _noteController = TextEditingController(text: widget.habit?.note ?? '');
    _selectedIcon = widget.habit?.icon ?? habitIconOptions.keys.first;
    _selectedColor = widget.habit?.color ?? habitColors.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      HapticFeedback.selectionClick();
      return;
    }
    HapticFeedback.lightImpact();
    Navigator.of(context).pop(
      HabitEditorResult.save(
        HabitDraft(
          name: _nameController.text.trim(),
          note: _noteController.text.trim(),
          icon: _selectedIcon,
          color: _selectedColor,
        ),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final habit = widget.habit;
    if (habit == null) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: const Text('Delete this habit?'),
          content: Text(
            'This removes ${habit.name} and its check-in history. This cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (!mounted || confirmed != true) {
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(const HabitEditorResult.delete());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 12, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing ? 'Edit habit' : 'New habit',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isEditing
                            ? 'Adjust the details that keep you going.'
                            : 'Keep it small and easy to repeat.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Habit name',
                        hintText: 'e.g. Evening walk',
                      ),
                      validator: (value) {
                        final name = value?.trim() ?? '';
                        if (name.isEmpty) {
                          return 'Give your habit a name';
                        }
                        if (name.length > 40) {
                          return 'Keep the name under 40 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _noteController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      minLines: 1,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'A small note (optional)',
                        hintText: 'Why it matters to you',
                      ),
                      validator: (value) {
                        if ((value?.trim().length ?? 0) > 90) {
                          return 'Keep the note under 90 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Text('Choose an icon', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final entry in habitIconOptions.entries)
                          _IconChoice(
                            icon: entry.key,
                            label: entry.value,
                            selected: _selectedIcon == entry.key,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedIcon = entry.key);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('Choose a color', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (var index = 0; index < habitColors.length; index++)
                          _ColorChoice(
                            index: index,
                            color: habitColors[index],
                            selected: _selectedColor == habitColors[index],
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedColor = habitColors[index];
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.check_rounded),
                        label: Text(
                          _isEditing ? 'Save changes' : 'Add habit',
                        ),
                      ),
                    ),
                    if (_isEditing) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _confirmDelete,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: scheme.error,
                            side: BorderSide(
                              color: scheme.error.withValues(alpha: 0.5),
                            ),
                          ),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Delete habit'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: '$label icon',
        child: Material(
          color: selected
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 56,
              height: 56,
              child: Icon(
                icon,
                color: selected
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.index,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final display = AppTheme.habitAccent(color, theme.brightness);
    final checkColor =
        ThemeData.estimateBrightnessForColor(display) == Brightness.dark
            ? Colors.white
            : Colors.black87;
    return Tooltip(
      message: 'Color ${index + 1}',
      child: Semantics(
        button: true,
        selected: selected,
        label: 'Color ${index + 1}',
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.onSurface : Colors.transparent,
                width: 2,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: display,
              ),
              child: selected
                  ? Icon(Icons.check_rounded, size: 22, color: checkColor)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
