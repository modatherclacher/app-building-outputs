import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';

enum HabitEditorResult { saved, removed }

Future<void> showHabitEditor(
  BuildContext context,
  HabitTracker tracker, {
  Habit? habit,
}) async {
  final result = await showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        minChildSize: 0.6,
        maxChildSize: 0.96,
        snap: true,
        snapSizes: const <double>[0.6, 0.9, 0.96],
        builder: (context, scrollController) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: HabitEditorSheet(
              tracker: tracker,
              habit: habit,
              scrollController: scrollController,
            ),
          );
        },
      );
    },
  );

  if (result == null || !context.mounted) {
    return;
  }

  final message = switch (result) {
    HabitEditorResult.saved =>
      habit == null ? 'Habit added to your checklist.' : 'Habit updated.',
    HabitEditorResult.removed => 'Habit removed from your list.',
  };
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(content: Text(message)),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.tracker,
    required this.scrollController,
    this.habit,
  });

  final HabitTracker tracker;
  final ScrollController scrollController;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  static const List<IconData> _iconChoices = <IconData>[
    Icons.self_improvement_rounded,
    Icons.air_rounded,
    Icons.wb_sunny_rounded,
    Icons.water_drop_rounded,
    Icons.directions_walk_rounded,
    Icons.edit_note_rounded,
    Icons.favorite_rounded,
    Icons.bedtime_rounded,
    Icons.music_note_rounded,
    Icons.do_not_disturb_on_rounded,
    Icons.coffee_rounded,
    Icons.spa_rounded,
  ];

  late final TextEditingController _controller;
  late IconData _selectedIcon;
  late HabitTime _selectedTime;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.title ?? '');
    _selectedIcon = widget.habit?.icon ?? _iconChoices.first;
    _selectedTime = widget.habit?.time ?? HabitTime.morning;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final title = _controller.text.trim();
    if (title.isEmpty) {
      setState(() {
        _error = 'Give this habit a short name.';
      });
      return;
    }

    final saved = widget.habit == null
        ? widget.tracker.addHabit(
            title: title,
            icon: _selectedIcon,
            time: _selectedTime,
          )
        : widget.tracker.updateHabit(
            widget.habit!.id,
            title: title,
            icon: _selectedIcon,
            time: _selectedTime,
          );

    if (!saved) {
      setState(() {
        _error = 'That habit is already on your list.';
      });
      return;
    }

    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(HabitEditorResult.saved);
  }

  void _remove() {
    final habit = widget.habit;
    if (habit == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    widget.tracker.removeHabit(habit.id);
    Navigator.of(context).pop(HabitEditorResult.removed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isEditing = widget.habit != null;

    return SingleChildScrollView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            isEditing ? 'Edit habit' : 'Add a daily habit',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Keep it small enough to do on a busy day.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 44,
            onChanged: (_) {
              if (_error != null) {
                setState(() {
                  _error = null;
                });
              }
            },
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Take five slow breaths',
              errorText: _error,
            ),
          ),
          const SizedBox(height: 8),
          Text('Pick an icon', style: theme.textTheme.labelLarge),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (var index = 0; index < _iconChoices.length; index += 1)
                _IconChoice(
                  icon: _iconChoices[index],
                  selected: _selectedIcon == _iconChoices[index],
                  label: 'Icon option ${index + 1}',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedIcon = _iconChoices[index];
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('When do you plan to do it?', style: theme.textTheme.labelLarge),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: HabitTime.values.map((time) {
              return ChoiceChip(
                selected: _selectedTime == time,
                showCheckmark: false,
                avatar: Icon(
                  time.icon,
                  size: 18,
                  color: _selectedTime == time
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                ),
                label: Text(time.label),
                labelStyle: theme.textTheme.labelLarge?.copyWith(
                  color: _selectedTime == time
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                ),
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _selectedTime = time;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: _save,
            icon: Icon(isEditing ? Icons.check_rounded : Icons.add_rounded),
            label: Text(isEditing ? 'Save changes' : 'Add habit'),
          ),
          if (isEditing) ...<Widget>[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _remove,
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Remove habit'),
            ),
          ],
        ],
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.icon,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: Material(
          color: selected
              ? scheme.secondaryContainer
              : scheme.surfaceContainerHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 52,
              height: 52,
              child: Icon(
                icon,
                size: 26,
                color: selected
                    ? scheme.onSecondaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
