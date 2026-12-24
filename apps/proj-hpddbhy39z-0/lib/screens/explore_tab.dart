import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../state/scopes.dart';
import '../theme.dart';
import '../widgets/book_card.dart';
import '../widgets/common.dart';
import 'book_details_screen.dart';
import 'browse_screen.dart';
import 'search_screen.dart';

class ExploreTab extends StatelessWidget {
  const ExploreTab({super.key});

  void _openSearch(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
    );
  }

  void _openBrowse(
    BuildContext context, {
    LibraryCategory? category,
    BookKind? kind,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BrowseScreen(
          initialCategory: category,
          initialKind: kind,
        ),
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

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final topRated = [...controller.books]
      ..sort((a, b) => b.rating.compareTo(a.rating));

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
                  'استكشف',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
                Text(
                  'عالم من الأدب والفكر والصوت',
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
                tooltip: 'البحث المتقدم',
                onPressed: () => _openSearch(context),
                icon: const Icon(Icons.search_rounded),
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
                  child: Material(
                    color: colors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _openSearch(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              color: colors.onSurfaceVariant,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'ابحث عن كتاب، مؤلف، أو موضوع...',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.tune_rounded,
                              color: colors.primary,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                const SectionHeader(
                  title: 'تصنيفات المكتبة',
                  subtitle: 'اختر مجالًا يناسب مزاجك',
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 700
                          ? 4
                          : constraints.maxWidth >= 520
                              ? 3
                              : 2;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: LibraryCategory.values.length,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 80,
                        ),
                        itemBuilder: (context, index) {
                          final category = LibraryCategory.values[index];
                          return _CategoryTile(
                            category: category,
                            count: controller.booksInCategory(category).length,
                            palette:
                                coverPalettes[index % coverPalettes.length],
                            onTap: () =>
                                _openBrowse(context, category: category),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 28),
                const SectionHeader(
                  title: 'مجموعات مختارة',
                  subtitle: 'وجهات جاهزة لتبدأ منها',
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 132,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    clipBehavior: Clip.none,
                    children: [
                      _CollectionCard(
                        title: 'روايات لا تُنسى',
                        subtitle: 'حكايات خالدة من الأدب العربي والعالمي',
                        icon: Icons.auto_stories_rounded,
                        palette: coverPalettes[0],
                        onTap: () => _openBrowse(
                          context,
                          category: LibraryCategory.novels,
                        ),
                      ),
                      _CollectionCard(
                        title: 'صوتيات للسفر',
                        subtitle: 'كتب كاملة ترافقك في الطريق',
                        icon: Icons.headphones_rounded,
                        palette: coverPalettes[2],
                        onTap: () =>
                            _openBrowse(context, kind: BookKind.audio),
                      ),
                      _CollectionCard(
                        title: 'بودكاست الفكر',
                        subtitle: 'حوارات وحلقات في الأدب والحياة',
                        icon: Icons.podcasts_rounded,
                        palette: coverPalettes[3],
                        onTap: () =>
                            _openBrowse(context, kind: BookKind.podcast),
                      ),
                      _CollectionCard(
                        title: 'شعر عربي',
                        subtitle: 'قصائد تترنم بها الذاكرة',
                        icon: Icons.history_edu_rounded,
                        palette: coverPalettes[1],
                        onTap: () => _openBrowse(
                          context,
                          category: LibraryCategory.poetry,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                SectionHeader(
                  title: 'الأعلى تقييمًا',
                  subtitle: '${arDigits(controller.books.length)} عملًا في مكتبتك',
                  actionLabel: 'عرض الكل',
                  onAction: () => _openBrowse(context),
                ),
                const SizedBox(height: 14),
                for (final book in topRated.take(5))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BookListTile(
                      book: book,
                      onTap: () => _openBook(context, book),
                    ),
                  ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.count,
    required this.palette,
    required this.onTap,
  });

  final LibraryCategory category;
  final int count;
  final CoverPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.outlineVariant),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                palette.start.withValues(alpha: 0.34),
                colors.surfaceContainer,
              ],
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.end.withValues(alpha: 0.34),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: palette.accent.withValues(alpha: 0.24),
                  ),
                ),
                child: Text(
                  category.emoji,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 18, height: 1.1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      category.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${arDigits(count)} ${count == 1 ? 'عمل' : 'أعمال'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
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

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.palette,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final CoverPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: SizedBox(
        width: 252,
        child: Material(
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  palette.start,
                  Color.lerp(palette.end, Colors.black, 0.18)!,
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.24),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: palette.accent.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Icon(icon, color: palette.accent, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: palette.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.ink.withValues(alpha: 0.82),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
