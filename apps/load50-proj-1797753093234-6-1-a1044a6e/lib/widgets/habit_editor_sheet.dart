import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/dates.dart';

class _EmojiOption {
  const _EmojiOption(this.emoji, this.label);

  final String emoji;
  final String label;
}

const List<_EmojiOption> _emojiOptions = [
  _EmojiOption('💧', 'Water'),
  _EmojiOption('📖', 'Read'),
  _EmojiOption('🏃', 'Move'),
  _EmojiOption('🧘', 'Meditate'),
  _EmojiOption('🌿', 'Stretch'),
  _EmojiOption('🥗', 'Eat well'),
  _EmojiOption('😴', 'Sleep'),
  _EmojiOption('✍️', 'Journal'),
  _EmojiOption('🎯', 'Focus'),
  _EmojiOption('🧹', 'Tidy'),
  _EmojiOption('☀️', 'Morning'),
  _EmojiOption('💊', 'Vitamins'),
  _EmojiOption('🚶', 'Walk'),
  _EmojiOption('🙏', 'Gratitude'),
  _EmojiOption('💻', 'Code'),
  _EmojiOption('🎸', 'Practice'),
];

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  final theme = Theme.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: theme.colorScheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SafeArea(
          top: false,
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.64,
            minChildSize: 0.64,
            maxChildSize: 0.95,
            snap: true,
            snapSizes: const [0.64, 0.95],
            builder: (context, scrollController) {
              return HabitEditorSheet(
                store: store,
                habit: habit,
                scrollController: scrollController,
              );
            },
          ),
        ),
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    required this.habit,
    required this.scrollController,
  });

  final HabitStore store;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  static const Map<String, Set<int>> _presets = {
    'Every day': Habit.allDays,
    'Weekdays': Habit.weekdays,
    'Weekends': Habit.weekends,
  };

  late final TextEditingController _nameController;
  late String _emoji;
  late HabitTone _tone;
  late Set<int> _days;
  String? _nameError;
  bool _daysError = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _emoji = habit?.emoji ?? '🎯';
    _tone = habit?.tone ?? HabitTone.forest;
    _days = {...(habit?.days ?? Habit.allDays)};
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  static bool _sameDays(Set<int> a, Set<int> b) =>
      a.length == b.length && a.containsAll(b);

  void _setDays(Set<int> days) {
    setState(() {
      _days = {...days};
      _daysError = false;
    });
  }

  void _toggleDay(int day, bool selected) {
    setState(() {
      if (selected) {
        _days.add(day);
      } else {
        _days.remove(day);
      }
      _daysError = false;
    });
  }

  void _close() {
    Navigator.of(context).pop();
  }

  void _save() {
    final name = _nameController.text.trim();
    final noDays = _days.isEmpty;
    if (name.isEmpty || noDays) {
      setState(() {
        _nameError = name.isEmpty ? 'Give your habit a short name.' : null;
        _daysError = noDays;
      });
      if (name.isEmpty && widget.scrollController.hasClients) {
        widget.scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    HapticFeedback.mediumImpact();
    if (widget.habit == null) {
      widget.store.addHabit(
        name: name,
        emoji: _emoji,
        tone: _tone,
        days: _days,
      );
    } else {
      widget.store.updateHabit(
        widget.habit!.copyWith(
          name: name,
          emoji: _emoji,
          tone: _tone,
          days: _days,
        ),
      );
    }
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(_isEditing ? 'Habit updated.' : 'Habit added.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      children: [
        Row(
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
                        ? 'Adjust the details that help you stay consistent.'
                        : 'Small steps, repeated daily.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Close',
              onPressed: _close,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Habit name',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 40,
          onChanged: (_) {
            if (_nameError != null) {
              setState(() => _nameError = null);
            }
          },
          decoration: InputDecoration(
            hintText: 'e.g. Drink a glass of water',
            errorText: _nameError,
            counterText: '',
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Pick an emoji',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in _emojiOptions)
              Tooltip(
                message: option.label,
                child: ChoiceChip(
                  label: Text(
                    option.emoji,
                    semanticsLabel: option.label,
                    style: const TextStyle(fontSize: 22, height: 1.1),
                  ),
                  selected: _emoji == option.emoji,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _emoji = option.emoji),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Color',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tone in HabitTone.values)
              ChoiceChip(
                avatar: CircleAvatar(
                  backgroundColor: tone.resolve(theme.brightness),
                  radius: 9,
                ),
                label: Text(tone.label),
                selected: _tone == tone,
                showCheckmark: false,
                onSelected: (_) => setState(() => _tone = tone),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Repeat on',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in _presets.entries)
              ChoiceChip(
                label: Text(preset.key),
                selected: _sameDays(_days, preset.value),
                onSelected: (_) => _setDays(preset.value),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var day = 1; day <= 7; day++)
              FilterChip(
                label: Text(
                  weekdayInitials[day - 1],
                  semanticsLabel: weekdayFullNames[day - 1],
                ),
                selected: _days.contains(day),
                onSelected: (selected) => _toggleDay(day, selected),
              ),
          ],
        ),
        if (_daysError)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Icon(Icons.error_outline_rounded,
                    size: 18, color: scheme.error),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Choose at least one day.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 24),
        Row(
          children: [
            TextButton(onPressed: _close, child: const Text('Cancel')),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton.icon(
                onPressed: _save,
                icon:
                    Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
                label: Text(_isEditing ? 'Save changes' : 'Add habit'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
