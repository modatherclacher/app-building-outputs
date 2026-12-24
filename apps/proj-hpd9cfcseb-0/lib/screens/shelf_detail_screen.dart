import 'package:flutter/material.dart';

import '../scope.dart';
import '../store.dart';
import '../widgets/book_card.dart';
import '../widgets/common.dart';
import 'book_details_screen.dart';

class ShelfDetailScreen extends StatelessWidget {
  const ShelfDetailScreen({super.key, required this.shelfId});

  final String shelfId;

  Future<void> _deleteShelf(BuildContext context) async {
    final store = LibraryScope.read(context);
    final shelf = store.shelfById(shelfId);
    if (shelf == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('حذف الرف؟'),
          content: Text(
            'سيُحذف رف «${shelf.name}» فقط، وتبقى الكتب في مكتبتك.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('حذف الرف'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && context.mounted) {
      final navigator = Navigator.of(context);
      store.deleteShelf(shelfId);
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = LibraryScope.of(context);
    final shelf = store.shelfById(shelfId);
    final theme = Theme.of(context);

    if (shelf == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('رفوفي')),
        body: EmptyState(
          icon: Icons.collections_bookmark_outlined,
          title: 'الرف غير موجود',
          message: 'ربما حُذف هذا الرف من مكتبتك.',
          actionLabel: 'العودة إلى رفوفي',
          onAction: () => Navigator.of(context).pop(),
        ),
      );
    }

    final books = store.booksOnShelf(shelfId);

    return Scaffold(
      appBar: AppBar(
        title: Text(shelf.name),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'خيارات الرف',
            onSelected: (value) {
              if (value == 'delete') _deleteShelf(context);
            },
            itemBuilder: (_) => const [
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded),
                    SizedBox(width: 10),
                    Text('حذف الرف'),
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
              message: 'أضف كتبًا من المكتبة أو من صفحة أي كتاب لتظهر هنا.',
              actionLabel: 'أضف كتبًا من المكتبة',
              actionIcon: Icons.auto_stories_outlined,
              onAction: () {
                Navigator.of(context).pop();
                store.setTab(0);
              },
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                    child: Row(
                      children: [
                        Icon(
                          Icons.collections_bookmark_rounded,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${arabicDigits(books.length)} كتاب في هذا الرف',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverBookGrid(
                  books: books,
                  onTap: (book) {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BookDetailsScreen(bookId: book.id),
                      ),
                    );
                  },
                  onRemove: (book) {
                    final removed = store.removeFromShelf(shelfId, book.id);
                    if (removed) {
                      showAppSnack(context, 'أُزيل «${book.title}» من الرف');
                    }
                  },
                ),
              ],
            ),
    );
  }
}
