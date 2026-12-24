import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/scopes.dart';
import 'common.dart';

const List<String> shelfEmojis = [
  '📚',
  '🌙',
  '☕',
  '🌿',
  '✨',
  '🕯️',
  '🌊',
  '🪶',
  '🏛️',
  '🎧',
  '🗺️',
  '💭',
  '🌹',
  '🔖',
  '🎭',
  '🌅',
];

Future<Shelf?> showCreateShelfSheet(BuildContext context) {
  return showDetentSheet<Shelf>(
    context,
    initialSize: 0.64,
    minSize: 0.48,
    maxSize: 0.9,
    builder: (sheetContext, scrollController) {
      return _CreateShelfContent(scrollController: scrollController);
    },
  );
}

class _CreateShelfContent extends StatefulWidget {
  const _CreateShelfContent({required this.scrollController});

  final ScrollController scrollController;

  @override
  State<_CreateShelfContent> createState() => _CreateShelfContentState();
}

class _CreateShelfContentState extends State<_CreateShelfContent> {
  final TextEditingController _nameController = TextEditingController();
  String _emoji = '📚';
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'اكتب اسمًا للرف أولًا.');
      return;
    }
    final controller = LibraryScope.read(context);
    final shelf = controller.createShelf(name, _emoji);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(shelf);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text('رف جديد', style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          'اجمع كتبك المفضلة في رف يحمل اسمًا يليق بها.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _nameController,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'اسم الرف',
            hintText: 'مثال: روايات لا تُنسى',
            errorText: _error,
            prefixIcon: const Icon(Icons.bookmarks_outlined),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'اختر رمزًا للرف',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        EmojiSelector(
          selected: _emoji,
          onChanged: (emoji) {
            HapticFeedback.selectionClick();
            setState(() => _emoji = emoji);
          },
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.add_rounded),
          label: const Text('إنشاء الرف'),
        ),
      ],
    );
  }
}

Future<void> showShelfPickerSheet(BuildContext context, String bookId) {
  return showDetentSheet<void>(
    context,
    initialSize: 0.7,
    minSize: 0.45,
    maxSize: 0.92,
    builder: (sheetContext, scrollController) {
      return _ShelfPickerContent(
        bookId: bookId,
        scrollController: scrollController,
      );
    },
  );
}

class _ShelfPickerContent extends StatefulWidget {
  const _ShelfPickerContent({
    required this.bookId,
    required this.scrollController,
  });

  final String bookId;
  final ScrollController scrollController;

  @override
  State<_ShelfPickerContent> createState() => _ShelfPickerContentState();
}

class _ShelfPickerContentState extends State<_ShelfPickerContent> {
  bool _creating = false;
  String _newEmoji = '📚';
  String? _error;
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _createAndAdd() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'اكتب اسمًا للرف.');
      return;
    }
    final controller = LibraryScope.read(context);
    final shelf = controller.createShelf(name, _newEmoji);
    controller.toggleBookInShelf(shelf.id, widget.bookId);
    HapticFeedback.mediumImpact();
    setState(() {
      _creating = false;
      _error = null;
      _nameController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final book = controller.bookById(widget.bookId);

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text('أضف إلى الرف', style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          book == null
              ? 'اختر الرفوف التي تريد وضع الكتاب فيها.'
              : 'اختر رفًا واحدًا أو أكثر لوضع «${book.title}» فيه.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        for (final shelf in controller.shelves)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ShelfToggleTile(
              shelf: shelf,
              selected: shelf.bookIds.contains(widget.bookId),
              onTap: () {
                HapticFeedback.selectionClick();
                controller.toggleBookInShelf(shelf.id, widget.bookId);
              },
            ),
          ),
        const SizedBox(height: 8),
        if (!_creating)
          OutlinedButton.icon(
            onPressed: () => setState(() {
              _creating = true;
              _error = null;
            }),
            icon: const Icon(Icons.create_new_folder_outlined),
            label: const Text('إنشاء رف جديد وإضافة الكتاب'),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'رف جديد',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameController,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _createAndAdd(),
                  decoration: InputDecoration(
                    labelText: 'اسم الرف',
                    hintText: 'مثال: قراءات السفر',
                    errorText: _error,
                  ),
                ),
                const SizedBox(height: 14),
                EmojiSelector(
                  selected: _newEmoji,
                  onChanged: (emoji) {
                    HapticFeedback.selectionClick();
                    setState(() => _newEmoji = emoji);
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() {
                          _creating = false;
                          _error = null;
                        }),
                        child: const Text('إلغاء'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _createAndAdd,
                        child: const Text('إنشاء وإضافة'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ShelfToggleTile extends StatelessWidget {
  const _ShelfToggleTile({
    required this.shelf,
    required this.selected,
    required this.onTap,
  });

  final Shelf shelf;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: selected ? colors.primaryContainer : colors.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? colors.primary.withValues(alpha: 0.22)
                      : colors.surfaceContainerHigh,
                ),
                child: Text(
                  shelf.emoji,
                  style: const TextStyle(fontSize: 20),
                  textDirection: TextDirection.ltr,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shelf.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? colors.onPrimaryContainer
                            : colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${arDigits(shelf.bookIds.length)} كتب',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: selected
                            ? colors.onPrimaryContainer.withValues(alpha: 0.8)
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? colors.primary : colors.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmojiSelector extends StatelessWidget {
  const EmojiSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final emoji in shelfEmojis)
          Semantics(
            button: true,
            selected: emoji == selected,
            label: 'رمز $emoji',
            child: Material(
              color: emoji == selected
                  ? colors.primaryContainer
                  : colors.surfaceContainer,
              shape: CircleBorder(
                side: BorderSide(
                  color: emoji == selected
                      ? colors.primary
                      : colors.outlineVariant,
                  width: emoji == selected ? 1.8 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onChanged(emoji),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: Text(
                      emoji,
                      style: const TextStyle(fontSize: 20),
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
