import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../state/scopes.dart';
import '../widgets/book_card.dart';
import '../widgets/common.dart';
import 'book_details_screen.dart';
import 'browse_screen.dart';

class ShelfDetailScreen extends StatelessWidget {
  const ShelfDetailScreen({super.key, required this.shelfId});

  final String shelfId;

  void _openBook(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(bookId: book.id),
      ),
    );
  }

  Future<void> _deleteShelf(BuildContext context, Shelf shelf) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('حذف الرف؟'),
          content: Text(
            'سيُحذف رف «${shelf.name}» مع ترتيبه الخاص، وتبقى الكتب نفسها في مكتبتك.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
    LibraryScope.read(context).deleteShelf(shelf.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('تم حذف رف «${shelf.name}».')),
      );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final shelf = controller.shelfById(shelfId);
    if (shelf == null) {
      return Scaffold(
        appBar: const ScreenTopBar(title: 'الرف'),
        body: EmptyState(
          icon: Icons.folder_off_outlined,
          title: 'هذا الرف لم يعد موجودًا',
          message: 'ربما حذفته سابقًا. يمكنك إنشاء رفوف جديدة من صفحة «رفوفي».',
          actionLabel: 'رجوع',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }

    final books = <Book>[
      for (final id in shelf.bookIds)
        if (controller.bookById(id) != null) controller.bookById(id)!,
    ];
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final countLabel =
        '${arDigits(books.length)} ${books.length == 1 ? 'كتاب' : 'كتب'} في هذا الرف';

    return Scaffold(
      appBar: ScreenTopBar(
        title: '${shelf.emoji} ${shelf.name}',
        subtitle: countLabel,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'خيارات الرف',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) {
              if (value == 'delete') _deleteShelf(context, shelf);
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      color: colors.error,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'حذف الرف',
                      style: TextStyle(color: colors.error),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: books.isEmpty
          ? EmptyState(
              icon: Icons.collections_bookmark_outlined,
              title: 'هذا الرف فارغ',
              message:
                  'أضف كتبك المفضلة إلى هذا الرف من صفحة أي كتاب عبر زر «أضف إلى الرف».',
              actionLabel: 'تصفح الكتب',
              onAction: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const BrowseScreen(),
                  ),
                );
              },
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 18,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'لمسة شخصية من مكتبتك: رتّب الكتب كما يحلو لك.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: BookGrid(
                    books: books,
                    onTap: (book) => _openBook(context, book),
                  ),
                ),
              ],
            ),
    );
  }
}
