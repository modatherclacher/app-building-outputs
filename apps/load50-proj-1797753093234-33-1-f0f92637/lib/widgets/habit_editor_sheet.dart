import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import 'emoji_bubble.dart';

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.emoji,
    required this.color,
  });

  final String name;
  final String emoji;
  final Color color;
}

class HabitEditorResult {
  const HabitEditorResult.save(HabitDraft this.draft) : delete = false;

  const HabitEditorResult.delete()
      : draft = null,
        delete = true;

  final HabitDraft? draft;
  final bool delete;
}

Future<void> showHabitEditorSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final HabitEditorResult? result =
      await showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (BuildContext sheetContext) {
      return _HabitEditorSheet(store: store, habit: habit);
    },
  );

  if (result == null) {
    return;
  }

  if (result.delete) {
    if (habit == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    store.deleteHabit(habit.id);
    messenger.showSnackBar(SnackBar(content: Text('${habit.name} deleted')));
    return;
  }

  final HabitDraft? draft = result.draft;
  if (draft == null) {
    return;
  }

  final bool saved;
  if (habit == null) {
    saved = store.addHabit(
      name: draft.name,
      emoji: draft.emoji,
      color: draft.color,
    );
  } else {
    saved = store.updateHabit(
      habit.id,
      name: draft.name,
      emoji: draft.emoji,
      color: draft.color,
    );
  }

  if (!saved) {
    messenger.showSnackBar(
      const SnackBar(content: Text('A habit with that name already exists.')),
    );
    return;
  }

  HapticFeedback.lightImpact();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        habit == null
            ? '${draft.name} added to your checklist'
            : '${draft.name} updated',
      ),
    ),
  );
}

class _HabitEditorSheet extends StatefulWidget {
  const _HabitEditorSheet({required this.store, this.habit});

  final HabitStore store;
  final Habit? habit;

  @override
  State<_HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<_HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _emoji;
  late Color _color;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _nameController.addListener(_handleNameChanged);
    _emoji = widget.habit?.emoji ?? kHabitEmojis.first;
    _color = widget.habit?.color ?? kHabitPalette.first.color;
  }

  @override
  void dispose() {
    _nameController.removeListener(_handleNameChanged);
    _nameController.dispose();
    super.dispose();
  }

  void _handleNameChanged() {
    setState(() {});
  }

  String? _validateName(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Give this habit a short name.';
    }
    if (text.length > 32) {
      return 'Keep the name to 32 characters or fewer.';
    }
    if (widget.store.nameIsTaken(text, excludingId: widget.habit?.id)) {
      return 'You already have a habit with this name.';
    }
    return null;
  }

  void _submit() {
    final bool valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context).pop(
      HabitEditorResult.save(
        HabitDraft(
          name: _nameController.text.trim(),
          emoji: _emoji,
          color: _color,
        ),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final Habit? habit = widget.habit;
    if (habit == null) {
      return;
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete ${habit.name}?'),
          content: const Text(
            'This removes the habit and its check-in history.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pop(const HabitEditorResult.delete());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final String previewName = _nameController.text.trim().isEmpty
        ? (_isEditing ? 'Your habit' : 'Your new habit')
        : _nameController.text.trim();

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.96,
        minChildSize: 0.6,
        maxChildSize: 0.96,
        snap: true,
        builder: (BuildContext context, ScrollController scrollController) {
          return Material(
            color: scheme.surfaceContainerLow,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: scheme.onSurfaceVariant.withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              _isEditing ? 'Edit habit' : 'New habit',
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Close',
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isEditing
                            ? 'Update how this habit shows up on your checklist.'
                            : 'Pick something small you can repeat each day.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Color.alphaBlend(
                            scheme.surfaceContainerHighest.withValues(
                              alpha: 0.65,
                            ),
                            scheme.surfaceContainerLow,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: <Widget>[
                            EmojiBubble(
                              emoji: _emoji,
                              color: _color,
                              size: 48,
                              fontSize: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    previewName,
                                    style: theme.textTheme.titleMedium,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Every day',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('Habit name', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameController,
                        autofocus: !_isEditing,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.done,
                        maxLength: 32,
                        validator: _validateName,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: const InputDecoration(
                          hintText: 'e.g. Stretch daily',
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('Choose an emoji',
                          style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 10,
                        children: <Widget>[
                          for (final String emoji in kHabitEmojis)
                            _buildEmojiChoice(emoji),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text('Pick a color', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (final HabitPaletteOption option in kHabitPalette)
                            _buildColorChoice(option),
                        ],
                      ),
                      const SizedBox(height: 28),
                      FilledButton.icon(
                        key: const Key('habit-editor-save'),
                        onPressed: _submit,
                        icon: Icon(
                          _isEditing ? Icons.check_rounded : Icons.add_rounded,
                        ),
                        label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                      ),
                      if (_isEditing) ...<Widget>[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: _confirmDelete,
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.error,
                          ),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Delete habit'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmojiChoice(String emoji) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool selected = emoji == _emoji;

    return Semantics(
      label: 'Emoji $emoji',
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _emoji = emoji);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? scheme.primary
                  : scheme.outlineVariant.withValues(alpha: 0.65),
              width: selected ? 2 : 1,
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: <Widget>[
              MediaQuery.withNoTextScaling(
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 22, height: 1),
                ),
              ),
              if (selected)
                Positioned(
                  top: -6,
                  right: -6,
                  child: Container(
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: scheme.onPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColorChoice(HabitPaletteOption option) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool selected = option.color == _color;
    final Color accent = context.habitAccent(option.color);

    return Semantics(
      label: '${option.name} color',
      button: true,
      selected: selected,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _color = option.color);
        },
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              width: selected ? 46 : 40,
              height: selected ? 46 : 40,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? scheme.onSurface : Colors.transparent,
                  width: 3,
                ),
              ),
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      size: 22,
                      color: onHabitAccent(accent),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
