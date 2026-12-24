import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../state/scopes.dart';
import '../widgets/book_card.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import '../widgets/shelf_sheets.dart';
import 'book_details_screen.dart';
import 'browse_screen.dart';
import 'shelf_detail_screen.dart';

class ShelvesTab extends StatelessWidget {
  const ShelvesTab({super.key});

  Future<void> _createShelf(BuildContext context) async {
    final shelf = await showCreateShelfSheet(context);
    if (shelf == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'تم إنشاء رف «${shelf.name}». أضف إليه كتبًا من صفحة أي كتاب.',
          ),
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
  }

  void _openShelf(BuildContext context, Shelf shelf) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShelfDetailScreen(shelfId: shelf.id),
      ),
    );
  }

  void _openBook(BuildContext context, Book book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailsScreen(bookId: book.id),
      ),
    );
  }

  void _openBrowse(BuildContext context, BrowseScreen screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final favorites = controller.favoriteBooks;
    final completed = controller.completedBooks;
    final shelves = controller.shelves;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            floating: true,
            titleSpacing: 20,
            backgroundColor: theme.scaffoldBackgroundColor,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'رفوفي',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
                Text(
                  'مجموعاتك الخاصة من الكتب',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'إنشاء رف جديد',
                onPressed: () => _createShelf(context),
                icon: const Icon(Icons.create_new_folder_outlined),
              ),
              const SizedBox(width: 4),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _FavoritesCard(
                    count: favorites.length,
                    onTap: () => _openBrowse(
                      context,
                      const BrowseScreen(favoritesOnly: true),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                SectionHeader(
                  title: 'رفوفك',
                  subtitle: shelves.isEmpty
                      ? 'أنشئ أول رف يجمع كتبك المفضلة'
                      : '${arDigits(shelves.length)} ${shelves.length == 1 ? 'رف' : 'رفوف'} ترتبها كما يحلو لك',
                  actionLabel: 'رف جديد',
                  onAction: () => _createShelf(context),
                ),
                const SizedBox(height: 12),
                if (shelves.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: EmptyState(
                      compact: true,
                      icon: Icons.collections_bookmark_outlined,
                      title: 'لا توجد رفوف بعد',
                      message:
                          'أنشئ رفًا باسم جميل واختر رمزًا يعبر عن مزاج قراءتك.',
                      actionLabel: 'إنشاء رف جديد',
                      onAction: () => _createShelf(context),
                    ),
                  )
                else
                  for (final shelf in shelves)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: _ShelfCard(
                        shelf: shelf,
                        books: [
                          for (final id in shelf.bookIds)
                            if (controller.bookById(id) != null)
                              controller.bookById(id)!,
                        ],
                        onTap: () => _openShelf(context, shelf),
                        onDelete: () => _deleteShelf(context, shelf),
                      ),
                    ),
                if (completed.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  SectionHeader(
                    title: 'كتب أنهيتها',
                    subtitle: 'إنجازاتك القرائية تستحق الاحتفاء',
                    actionLabel: 'عرض الكل',
                    onAction: () => _openBrowse(
                      context,
                      const BrowseScreen(completedOnly: true),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 268,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      clipBehavior: Clip.none,
                      itemCount: completed.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final book = completed[index];
                        return BookCard(
                          book: book,
                          width: 112,
                          onTap: () => _openBook(context, book),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoritesCard extends StatelessWidget {
  const _FavoritesCard({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final subtitle = count == 0
        ? 'اضغط على القلب في أي كتاب ليظهر هنا'
        : '${arDigits(count)} ${count == 1 ? 'كتاب' : 'كتب'} تحبها وتعود إليها';

    return Material(
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color.lerp(colors.tertiaryContainer, colors.surfaceContainer, 0.15)!,
              Color.lerp(colors.tertiaryContainer, colors.surface, 0.55)!,
            ],
          ),
          border: Border.all(
            color: colors.tertiary.withValues(alpha: 0.26),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.tertiary.withValues(alpha: 0.2),
                    border: Border.all(
                      color: colors.tertiary.withValues(alpha: 0.36),
                    ),
                  ),
                  child: Icon(
                    Icons.favorite_rounded,
                    color: colors.tertiary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'المفضلة',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.onTertiaryContainer,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onTertiaryContainer.withValues(
                            alpha: 0.78,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_left_rounded,
                  color: colors.onTertiaryContainer.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShelfCard extends StatelessWidget {
  const _ShelfCard({
    required this.shelf,
    required this.books,
    required this.onTap,
    required this.onDelete,
  });

  final Shelf shelf;
  final List<Book> books;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final preview = books.take(5).toList();
    final countLabel =
        '${arDigits(books.length)} ${books.length == 1 ? 'كتاب' : 'كتب'}';

    return Material(
      color: colors.surfaceContainer,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: colors.outlineVariant),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.primaryContainer.withValues(alpha: 0.55),
                      border: Border.all(
                        color: colors.primary.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Text(
                      shelf.emoji,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 22, height: 1.1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          shelf.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          countLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'خيارات الرف',
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                    onSelected: (value) {
                      if (value == 'delete') onDelete();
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
              const SizedBox(height: 10),
              if (preview.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.library_add_outlined,
                        size: 24,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'أضف كتبًا من صفحة أي كتاب عبر زر «أضف إلى الرف».',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: preview.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return BookCover(
                        book: preview[index],
                        width: 48,
                        height: 70,
                        radius: 10,
                        showShadow: false,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
