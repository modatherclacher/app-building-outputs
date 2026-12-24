import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state/app_state.dart';

const List<String> shelfEmojis = [
  '📚',
  '⭐',
  '🌙',
  '🌿',
  '🏛️',
  '✒️',
  '🧠',
  '🗺️',
  '💭',
  '🎧',
  '🌍',
  '❤️',
];

Future<Shelf?> showCreateShelfDialog(
  BuildContext context,
  AppState state, {
  String? initialEmoji,
}) {
  return showDialog<Shelf>(
    context: context,
    builder: (_) => _CreateShelfDialog(state: state, initialEmoji: initialEmoji),
  );
}

class _CreateShelfDialog extends StatefulWidget {
  const _CreateShelfDialog({required this.state, this.initialEmoji});

  final AppState state;
  final String? initialEmoji;

  @override
  State<_CreateShelfDialog> createState() => _CreateShelfDialogState();
}

class _CreateShelfDialogState extends State<_CreateShelfDialog> {
  final TextEditingController _nameController = TextEditingController();
  late String _emoji;

  @override
  void initState() {
    super.initState();
    _emoji = shelfEmojis.contains(widget.initialEmoji)
        ? widget.initialEmoji!
        : shelfEmojis.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    HapticFeedback.selectionClick();
    final shelf = widget.state.createShelf(
      name: _nameController.text,
      emoji: _emoji,
      paletteIndex: widget.state.shelves.length,
    );
    Navigator.of(context).pop(shelf);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AlertDialog(
      scrollable: true,
      title: const Text('إنشاء رف جديد'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'اسم الرف',
              hintText: 'مثل: قراءات الشتاء',
            ),
          ),
          const SizedBox(height: 16),
          Text('اختر رمزًا للرف', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final emoji in shelfEmojis)
                ChoiceChip(
                  label: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.15,
                    child: Text(emoji, style: const TextStyle(fontSize: 20)),
                  ),
                  selected: _emoji == emoji,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _emoji = emoji);
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'يمكنك إضافة الكتب إلى الرف لاحقًا من صفحة أي كتاب، عبر زر «إضافة إلى رف».',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('إنشاء الرف'),
        ),
      ],
    );
  }
}
