import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/habit_visuals.dart';

Future<void> showHabitEditorSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        initialChildSize: 0.92,
        minChildSize: 0.62,
        maxChildSize: 0.92,
        snap: true,
        snapSizes: const [0.62, 0.92],
        expand: false,
        builder: (context, scrollController) {
          return HabitEditorSheet(
            store: store,
            habit: habit,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    required this.scrollController,
    this.habit,
  });

  final HabitStore store;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late String _iconKey;
  late int _colorIndex;
  late Set<int> _weekdays;
  String? _nameError;
  String? _daysError;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _iconKey = habit?.iconKey ?? habitIconOptions.first.key;
    _colorIndex = habit?.colorIndex ?? 0;
    _weekdays = habit != null ? {...habit.weekdays} : allWeekdays.toSet();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _selectIcon(String key) {
    if (_iconKey == key) {
      return;
    }
    setState(() => _iconKey = key);
    HapticFeedback.selectionClick();
  }

  void _selectColor(int index) {
    if (_colorIndex == index) {
      return;
    }
    setState(() => _colorIndex = index);
    HapticFeedback.selectionClick();
  }

  void _applyPreset(List<int> days) {
    setState(() {
      _weekdays = days.toSet();
      _daysError = null;
    });
    HapticFeedback.selectionClick();
  }

  void _toggleDay(int day, bool selected) {
    setState(() {
      if (selected) {
        _weekdays.add(day);
        _daysError = null;
      } else if (_weekdays.length == 1) {
        _daysError = 'Keep at least one day selected.';
      } else {
        _weekdays.remove(day);
        _daysError = null;
      }
    });
    HapticFeedback.selectionClick();
  }

  void _save() {
    final name = _nameController.text.trim();
    String? nameError;
    if (name.isEmpty) {
      nameError = 'Give your habit a short name.';
    }
    String? daysError;
    if (_weekdays.isEmpty) {
      daysError = 'Pick at least one day.';
    }
    if (nameError != null || daysError != null) {
      setState(() {
        _nameError = nameError;
        _daysError = daysError;
      });
      return;
    }

    if (_isEditing) {
      widget.store.updateHabit(
        widget.habit!.copyWith(
          name: name,
          iconKey: _iconKey,
          colorIndex: _colorIndex,
          weekdays: _weekdays,
        ),
      );
    } else {
      widget.store.addHabit(
        name: name,
        iconKey: _iconKey,
        colorIndex: _colorIndex,
        weekdays: _weekdays,
      );
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = theme.brightness;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: widget.scrollController,
        padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset + safeBottom),
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isEditing ? 'Edit habit' : 'New habit',
                      style: theme.textTheme.headlineSmall?.copyWith(color: scheme.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isEditing
                          ? 'Tune the details and keep going.'
                          : 'Small, specific, and repeatable works best.',
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
                tooltip: 'Close',
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            onChanged: (_) {
              if (_nameError != null) {
                setState(() => _nameError = null);
              }
            },
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Drink a glass of water',
              errorText: _nameError,
              prefixIcon: const Icon(Icons.edit_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Text('Choose an icon', style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface)),
          const SizedBox(height: 4),
          Text(
            'Tap the one that fits your habit.',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: habitIconOptions.map((option) {
              return _IconChoice(
                option: option,
                selected: option.key == _iconKey,
                onTap: () => _selectIcon(option.key),
              );
            }).toList(growable: false),
          ),
          const SizedBox(height: 24),
          Text('Pick a color', style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface)),
          const SizedBox(height: 4),
          Text(
            'It follows this habit across the app.',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List<Widget>.generate(HabitPalette.options.length, (index) {
              return _ColorChoice(
                option: HabitPalette.options[index],
                brightness: brightness,
                selected: index == _colorIndex,
                onTap: () => _selectColor(index),
              );
            }, growable: false),
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Repeat', style: theme.textTheme.titleMedium?.copyWith(color: scheme.onSurface)),
                    const SizedBox(height: 4),
                    Text(
                      'Pick the days this habit appears on your checklist.',
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    scheduleLabel(_weekdays),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _presetChip('Every day', allWeekdays),
              _presetChip('Weekdays', weekdayDays),
              _presetChip('Weekends', weekendDays),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: allWeekdays.map((day) {
              return FilterChip(
                label: Text(weekdayShortNames[day] ?? ''),
                selected: _weekdays.contains(day),
                onSelected: (selected) => _toggleDay(day, selected),
              );
            }).toList(growable: false),
          ),
          if (_daysError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline_rounded, size: 18, color: scheme.error),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _daysError!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _save,
              icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
              label: Text(_isEditing ? 'Save changes' : 'Add to checklist'),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _presetChip(String label, List<int> days) {
    return ChoiceChip(
      label: Text(label),
      selected: isWeekdaySet(_weekdays, days),
      onSelected: (_) => _applyPreset(days),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final HabitIconOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label} icon',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Tooltip(
          message: option.label,
          excludeFromSemantics: true,
          child: InkResponse(
            onTap: onTap,
            radius: 28,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 52,
              height: 52,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? scheme.primary : scheme.surfaceContainerHigh,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? scheme.primary
                              : scheme.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Icon(
                        option.icon,
                        size: 24,
                        color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (selected)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.tertiary,
                          shape: BoxShape.circle,
                          border: Border.all(color: scheme.surfaceContainerLow, width: 2),
                        ),
                        child: Icon(Icons.check_rounded, size: 12, color: scheme.onTertiary),
                      ),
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

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.option,
    required this.brightness,
    required this.selected,
    required this.onTap,
  });

  final HabitColorOption option;
  final Brightness brightness;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label} color',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Tooltip(
          message: option.label,
          excludeFromSemantics: true,
          child: InkResponse(
            onTap: onTap,
            radius: 24,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: option.container(brightness),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected
                          ? scheme.primary
                          : scheme.outlineVariant.withValues(alpha: 0.6),
                      width: selected ? 3 : 1,
                    ),
                  ),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: option.onContainer(brightness),
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
