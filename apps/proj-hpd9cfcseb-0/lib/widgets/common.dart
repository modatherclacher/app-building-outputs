import 'package:flutter/material.dart';

import '../models.dart';
import '../scope.dart';
import 'book_cover.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 34,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAction,
                icon: Icon(actionIcon ?? Icons.explore_outlined),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

void showAppSnack(
  BuildContext context,
  String message, {
  bool error = false,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final scheme = Theme.of(context).colorScheme;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 2),
      content: Row(
        children: [
          Icon(
            error
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: error ? scheme.error : scheme.primary,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

Future<Shelf?> showCreateShelfDialog(BuildContext context) {
  return showDialog<Shelf>(
    context: context,
    builder: (_) => const _CreateShelfDialog(),
  );
}

class _CreateShelfDialog extends StatefulWidget {
  const _CreateShelfDialog();

  @override
  State<_CreateShelfDialog> createState() => _CreateShelfDialogState();
}

class _CreateShelfDialogState extends State<_CreateShelfDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'اكتب اسمًا للرف أولًا');
      return;
    }
    final shelf = LibraryScope.read(context).createShelf(name);
    if (shelf == null) {
      setState(() => _error = 'يوجد رف بهذا الاسم بالفعل');
      return;
    }
    Navigator.of(context).pop(shelf);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('رف جديد'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'اجمع كتبك المفضلة في رف يحمل اسمًا يليق بك.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: 28,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              labelText: 'اسم الرف',
              hintText: 'مثل: قائمة الصيف',
              errorText: _error,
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

Future<void> showAddToShelfSheet(BuildContext context, Book book) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final scheme = Theme.of(sheetContext).colorScheme;
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.66,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const [0.66, 0.94],
        builder: (context, scrollController) {
          return Material(
            color: scheme.surfaceContainer,
            clipBehavior: Clip.antiAlias,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: _AddToShelfContent(
              book: book,
              scrollController: scrollController,
            ),
          );
        },
      );
    },
  );
}

class _AddToShelfContent extends StatelessWidget {
  const _AddToShelfContent({
    required this.book,
    required this.scrollController,
  });

  final Book book;
  final ScrollController scrollController;

  Future<void> _createShelf(BuildContext context) async {
    final shelf = await showCreateShelfDialog(context);
    if (shelf == null || !context.mounted) return;
    LibraryScope.read(context).addToShelf(shelf.id, book.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = LibraryScope.of(context);
    final shelves = store.shelves;
    return ListView(
      controller: scrollController,
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      children: [
        Center(
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            SizedBox(
              width: 46,
              child: BookCover(book: book, radius: 8),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('أضف إلى رف', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (shelves.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.collections_bookmark_outlined,
                  size: 32,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 10),
                Text(
                  'لا توجد أرفف بعد. أنشئ رفًا لتجمع فيه الكتب التي تحب.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => _createShelf(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('إنشاء رف جديد'),
                ),
              ],
            ),
          )
        else ...[
          for (final shelf in shelves)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: shelf.bookIds.contains(book.id),
              onChanged: (selected) {
                if (selected == true) {
                  store.addToShelf(shelf.id, book.id);
                } else {
                  store.removeFromShelf(shelf.id, book.id);
                }
              },
              title: Text(shelf.name),
              subtitle: Text('${shelf.bookIds.length} كتاب'),
              secondary: Icon(
                Icons.collections_bookmark_outlined,
                color: theme.colorScheme.primary,
              ),
              controlAffinity: ListTileControlAffinity.trailing,
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _createShelf(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('رف جديد'),
          ),
        ],
      ],
    );
  }
}
