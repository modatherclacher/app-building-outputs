import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

Future<void> showAddHabitSheet(
  BuildContext context,
  HabitStore store,
) async {
  final HabitDraft? draft = await showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext context) => const AddHabitSheet(),
  );
  if (draft == null || !context.mounted) {
    return;
  }
  store.addHabit(draft);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text('${draft.name} added to your day')),
    );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key});

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  int _emojiIndex = 0;
  Color _accent = HabitOptions.accents[0];
  bool _canSubmit = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleTextChanged);
  }

  void _handleTextChanged() {
    final bool canSubmit = _controller.text.trim().isNotEmpty;
    if (canSubmit != _canSubmit) {
      setState(() => _canSubmit = canSubmit);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleTextChanged)
      ..dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(
      HabitDraft(
        name: name,
        emoji: HabitOptions.emojis[_emojiIndex].symbol,
        accent: _accent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'New habit',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close',
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Choose something small enough to repeat on a busy day.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _controller,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                maxLength: 40,
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Read for ten minutes',
                  counterText: '',
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
              ),
              const SizedBox(height: 24),
              Text('Pick a symbol', style: theme.textTheme.titleSmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List<Widget>.generate(
                  HabitOptions.emojis.length,
                  (int index) {
                    final HabitEmoji option = HabitOptions.emojis[index];
                    return Tooltip(
                      message: option.label,
                      child: ChoiceChip(
                        label: Text(
                          option.symbol,
                          style: const TextStyle(fontSize: 20),
                        ),
                        selected: _emojiIndex == index,
                        showCheckmark: false,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _emojiIndex = index);
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Text('Pick an accent', style: theme.textTheme.titleSmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: List<Widget>.generate(
                  HabitOptions.accents.length,
                  (int index) {
                    final Color color = HabitOptions.accents[index];
                    return _AccentChoice(
                      color: color,
                      index: index,
                      selected: _accent == color,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _accent = color);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: _canSubmit ? _submit : null,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add habit'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentChoice extends StatelessWidget {
  const _AccentChoice({
    required this.color,
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Brightness colorBrightness = ThemeData.estimateBrightnessForColor(color);
    final Color checkColor =
        colorBrightness == Brightness.dark ? Colors.white : Colors.black;

    return Semantics(
      label: 'Accent color ${index + 1}',
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: selected
                    ? Border.all(color: scheme.onSurface, width: 3)
                    : Border.all(color: scheme.outlineVariant),
              ),
              child: selected
                  ? Icon(Icons.check_rounded, size: 20, color: checkColor)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
