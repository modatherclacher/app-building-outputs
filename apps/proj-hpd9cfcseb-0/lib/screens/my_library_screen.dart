import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../scope.dart';
import '../store.dart';
import '../widgets/book_card.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'add_book_sheet.dart';
import 'book_details_screen.dart';
import 'reader_screen.dart';
import 'shelf_detail_screen.dart';

class MyLibraryScreen extends StatelessWidget {
  const MyLibraryScreen({super.key});

  Future<void> _createShelf(BuildContext context) async {
    final shelf = await showCreateShelfDialog(context);
    if (shelf == null || !context.mounted) return;
    HapticFeedback.selectionClick();
    showAppSnack(context, 'أُنشئ رف «${shelf.name}»');
  }

  @override
  Widget build(BuildContext context) {
    final store = LibraryScope.of(context);
    final inProgress = store.inProgress;
    final favorites = store.favoriteBooks;
    final completed = store.completedEntries;
    final shelves = store.shelves;

    void openBook(Book book) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BookDetailsScreen(bookId: book.id),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('رفوفي'),
            actions: [
              IconButton(
                tooltip: 'إضافة كتاب',
                onPressed: () {
                  HapticFeedback.selectionClick();
                  openAddBookFlow(context);
                },
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _StatsGrid(
                inProgress: inProgress.length,
                completed: completed.length,
                favorites: favorites.length,
                shelves: shelves.length,
              ),
            ),
          ),
          if (inProgress.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: SectionHeader(
                title: 'متابعة القراءة',
                subtitle: 'عد إلى آخر صفحة توقفت عندها',
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final entry = inProgress[index];
                    final book = entry.key;
                    final progress = entry.value;
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == inProgress.length - 1 ? 0 : 10,
                      ),
                      child: _ReadingCard(
                        book: book,
                        progress: progress,
                        ratio: store.completionRatio(book.id),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          store.openBook(book.id);
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ReaderScreen(
                                book: book,
                                initialPage: progress.pageIndex,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  childCount: inProgress.length,
                ),
              ),
            ),
          ],
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'المفضلة',
              subtitle: favorites.isEmpty
                  ? null
                  : '${arabicDigits(favorites.length)} كتب تحبها',
            ),
          ),
          if (favorites.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _InlineEmpty(
                  icon: Icons.favorite_border_rounded,
                  title: 'لا توجد كتب في المفضلة',
                  message: 'اضغط على القلب في أي كتاب ليظهر هنا.',
                  actionLabel: 'اكتشف المكتبة',
                  actionIcon: Icons.auto_stories_outlined,
                  onAction: () => store.setTab(0),
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: BookStrip(
                books: favorites,
                onTap: openBook,
              ),
            ),
          if (completed.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: SectionHeader(
                title: 'كتب أتممتها',
                subtitle: 'إنجازاتك في رحلة القراءة',
              ),
            ),
            SliverToBoxAdapter(
              child: BookStrip(
                books: completed.map((entry) => entry.key).toList(),
                onTap: openBook,
              ),
            ),
          ],
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'رفوفي الخاصة',
              subtitle: 'مجموعات اخترتها بنفسك',
              trailing: TextButton.icon(
                onPressed: () => _createShelf(context),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text('رف جديد'),
              ),
            ),
          ),
          if (shelves.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _InlineEmpty(
                  icon: Icons.collections_bookmark_outlined,
                  title: 'اصنع أول رف لك',
                  message: 'اجمع الكتب التي تنوي قراءتها أو تحب أن تعود إليها.',
                  actionLabel: 'إنشاء رف',
                  actionIcon: Icons.add_rounded,
                  onAction: () => _createShelf(context),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final shelf = shelves[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == shelves.length - 1 ? 0 : 10,
                      ),
                      child: _ShelfTile(
                        shelf: shelf,
                        count: store.booksOnShelf(shelf.id).length,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ShelfDetailScreen(shelfId: shelf.id),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  childCount: shelves.length,
                ),
              ),
            ),
          if (inProgress.isEmpty)
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.inProgress,
    required this.completed,
    required this.favorites,
    required this.shelves,
  });

  final int inProgress;
  final int completed;
  final int favorites;
  final int shelves;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: width,
              child: _StatCard(
                icon: Icons.auto_stories_rounded,
                value: inProgress,
                label: 'قيد القراءة',
                color: scheme.primary,
              ),
            ),
            SizedBox(
              width: width,
              child: _StatCard(
                icon: Icons.workspace_premium_rounded,
                value: completed,
                label: 'كتب مكتملة',
                color: scheme.secondary,
              ),
            ),
            SizedBox(
              width: width,
              child: _StatCard(
                icon: Icons.favorite_rounded,
                value: favorites,
                label: 'في المفضلة',
                color: scheme.tertiary,
              ),
            ),
            SizedBox(
              width: width,
              child: _StatCard(
                icon: Icons.collections_bookmark_rounded,
                value: shelves,
                label: 'أرفف شخصية',
                color: scheme.primary,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.16),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  arabicDigits(value),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadingCard extends StatelessWidget {
  const _ReadingCard({
    required this.book,
    required this.progress,
    required this.ratio,
    required this.onTap,
  });

  final Book book;
  final ReadingProgress progress;
  final double ratio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final safeRatio = ratio.clamp(0.0, 1.0);
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 64, child: BookCover(book: book, radius: 10)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: safeRatio,
                        minHeight: 5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '${arabicDigits((safeRatio * 100).round())}٪',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'صفحة ${arabicDigits(progress.pageIndex + 1)} من ${arabicDigits(book.pageCount)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShelfTile extends StatelessWidget {
  const _ShelfTile({
    required this.shelf,
    required this.count,
    required this.onTap,
  });

  final Shelf shelf;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.surfaceContainerHighest,
                ),
                child: Icon(
                  Icons.collections_bookmark_rounded,
                  color: scheme.primary,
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
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${arabicDigits(count)} كتاب',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_left_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: scheme.primary),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: onAction,
            icon: Icon(actionIcon, size: 20),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
