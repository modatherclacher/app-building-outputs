import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_controller.dart';

enum HabitEditorAction { added, updated, deleted }

class HabitEditorResult {
  const HabitEditorResult._({
    required this.action,
    this.habit,
    this.deletion,
  });

  const HabitEditorResult.added(Habit habit)
      : this._(action: HabitEditorAction.added, habit: habit);

  const HabitEditorResult.updated() : this._(action: HabitEditorAction.updated);

  const HabitEditorResult.deleted(HabitDeletion deletion)
      : this._(action: HabitEditorAction.deleted, deletion: deletion);

  final HabitEditorAction action;
  final Habit? habit;
  final HabitDeletion? deletion;
}

Future<void> showHabitEditor(
  BuildContext context,
  HabitController controller, {
  Habit? habit,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final result = await showModalBottomSheet<HabitEditorResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (sheetContext) {
      final keyboardInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: DraggableScrollableSheet(
          initialChildSize: 0.92,
          minChildSize: 0.55,
          maxChildSize: 0.95,
          snap: true,
          snapSizes: const [0.6, 0.92],
          expand: false,
          builder: (context, scrollController) {
            return _HabitEditorSheet(
              controller: controller,
              initialHabit: habit,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );

  if (result == null) {
    return;
  }

  messenger.hideCurrentSnackBar();
  switch (result.action) {
    case HabitEditorAction.added:
      final added = result.habit!;
      messenger.showSnackBar(
        SnackBar(
          content: Text('${added.name} added to your checklist.'),
        ),
      );
    case HabitEditorAction.updated:
      messenger.showSnackBar(
        const SnackBar(content: Text('Habit updated.')),
      );
    case HabitEditorAction.deleted:
      final deletion = result.deletion!;
      messenger.showSnackBar(
        SnackBar(
          content: Text('${deletion.habit.name} removed.'),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              controller.restoreHabit(deletion);
              HapticFeedback.selectionClick();
            },
          ),
        ),
      );
  }
}

class _HabitEditorSheet extends StatefulWidget {
  const _HabitEditorSheet({
    required this.controller,
    required this.initialHabit,
    required this.scrollController,
  });

  final HabitController controller;
  final Habit? initialHabit;
  final ScrollController scrollController;

  @override
  State<_HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<_HabitEditorSheet> {
  late final TextEditingController _nameController;
  late IconData _selectedIcon;
  late DayPart _selectedPart;
  String? _errorText;

  bool get _isEditing => widget.initialHabit != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialHabit;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _selectedIcon = initial?.icon ?? habitIconOptions.first.icon;
    _selectedPart = initial?.part ?? DayPart.morning;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String get _selectedIconLabel {
    for (final option in habitIconOptions) {
      if (option.icon == _selectedIcon) {
        return option.label;
      }
    }
    return 'Custom';
  }

  void _clearError() {
    if (_errorText != null) {
      setState(() => _errorText = null);
    }
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Give your habit a short name.');
      return;
    }
    final initial = widget.initialHabit;
    if (widget.controller.hasHabitNamed(name, excludeId: initial?.id)) {
      setState(() => _errorText = 'You already have a habit with this name.');
      return;
    }

    FocusScope.of(context).unfocus();
    if (initial == null) {
      final created = widget.controller.addHabit(
        name: name,
        icon: _selectedIcon,
        part: _selectedPart,
      );
      HapticFeedback.lightImpact();
      Navigator.of(context).pop(HabitEditorResult.added(created));
    } else {
      widget.controller.updateHabit(
        habitId: initial.id,
        name: name,
        icon: _selectedIcon,
        part: _selectedPart,
      );
      HapticFeedback.lightImpact();
      Navigator.of(context).pop(const HabitEditorResult.updated());
    }
  }

  void _delete() {
    final initial = widget.initialHabit;
    if (initial == null) {
      return;
    }
    final deletion = widget.controller.removeHabit(initial.id);
    if (deletion == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(HabitEditorResult.deleted(deletion));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: ListView(
              controller: widget.scrollController,
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                _isEditing ? 'Edit habit' : 'New habit',
                                style: theme.textTheme.headlineSmall,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isEditing
                                  ? 'Adjust the name, time, or icon.'
                                  : 'Add something small you can repeat '
                                      'every day.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded),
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
                  onChanged: (_) => _clearError(),
                  decoration: InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Read 10 pages',
                    errorText: _errorText,
                    prefixIcon: const Icon(Icons.edit_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                const _FieldLabel('When will you do it?'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final part in DayPart.values)
                      _PartChoice(
                        part: part,
                        selected: part == _selectedPart,
                        onSelected: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedPart = part);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _selectedPart.helper,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                const _FieldLabel('Pick an icon'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final option in habitIconOptions)
                      _IconChoice(
                        option: option,
                        selected: option.icon == _selectedIcon,
                        onSelected: () {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedIcon = option.icon);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Selected icon: $_selectedIconLabel',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              border: Border(
                top: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                  if (_isEditing) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _delete,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: scheme.error,
                          side: BorderSide(
                            color: scheme.error.withValues(alpha: 0.6),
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
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _PartChoice extends StatelessWidget {
  const _PartChoice({
    required this.part,
    required this.selected,
    required this.onSelected,
  });

  final DayPart part;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = switch (part) {
      DayPart.morning => (
          background: scheme.primaryContainer,
          foreground: scheme.onPrimaryContainer,
        ),
      DayPart.afternoon => (
          background: scheme.secondaryContainer,
          foreground: scheme.onSecondaryContainer,
        ),
      DayPart.evening => (
          background: scheme.tertiaryContainer,
          foreground: scheme.onTertiaryContainer,
        ),
      DayPart.anytime => (
          background: scheme.surfaceContainerHighest,
          foreground: scheme.onSurface,
        ),
    };

    return ChoiceChip(
      label: Text(part.label),
      avatar: Icon(
        part.icon,
        size: 18,
        color: selected ? colors.foreground : scheme.onSurfaceVariant,
      ),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      selectedColor: colors.background,
      backgroundColor: scheme.surfaceContainerHigh,
      side: BorderSide(
        color: selected
            ? colors.foreground.withValues(alpha: 0.25)
            : scheme.outlineVariant,
      ),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? colors.foreground : scheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.selected,
    required this.onSelected,
  });

  final HabitIconOption option;
  final bool selected;
  final VoidCallback onSelected;

  void _handleTap() {
    HapticFeedback.selectionClick();
    onSelected();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: option.label,
      child: Semantics(
        button: true,
        selected: selected,
        label: '${option.label} icon',
        excludeSemantics: true,
        onTap: _handleTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer
                : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
            border:
                selected ? Border.all(color: scheme.primary, width: 2) : null,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _handleTap,
              child: Center(
                child: Icon(
                  option.icon,
                  size: 26,
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
