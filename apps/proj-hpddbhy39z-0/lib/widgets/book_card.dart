import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/scopes.dart';
import 'book_cover.dart';

class BookCard extends StatelessWidget {
  const BookCard({
    super.key,
    required this.book,
    this.width = 138,
    this.onTap,
    this.showProgress = true,
  });

  final Book book;
  final double width;
  final VoidCallback? onTap;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final controller = LibraryScope.of(context);
    final completed = controller.isCompleted(book.id);
    final progress = controller.progressPercent(book.id);

    return SizedBox(
      width: width,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  children: [
                    BookCover(book: book, width: width, radius: 16),
                    if (completed)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.surface,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: colors.onPrimary,
                          ),
                        ),
                      ),
                    if (showProgress && progress > 0.005)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(16),
                          ),
                          child: LinearProgressIndicator(
                            value: completed ? 1 : progress,
                            minHeight: 4,
                            color: colors.primary,
                            backgroundColor: Colors.black.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  book.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 14.5,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BookGrid extends StatelessWidget {
  const BookGrid({
    super.key,
    required this.books,
    required this.onTap,
    this.padding = const EdgeInsets.fromLTRB(20, 4, 20, 28),
    this.minCardWidth = 120,
    this.spacing = 14,
    this.runSpacing = 20,
  });

  final List<Book> books;
  final ValueChanged<Book> onTap;
  final EdgeInsetsGeometry padding;
  final double minCardWidth;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    final inset = padding.resolve(Directionality.of(context));
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = (constraints.maxWidth - inset.horizontal)
            .clamp(0.0, double.infinity)
            .toDouble();
        final columns = ((available + spacing) / (minCardWidth + spacing))
            .round()
            .clamp(1, 6);
        final cardWidth = ((available - spacing * (columns - 1)) / columns)
            .clamp(72.0, 220.0)
            .toDouble();
        return SingleChildScrollView(
          padding: padding,
          child: Wrap(
            spacing: spacing,
            runSpacing: runSpacing,
            children: [
              for (final book in books)
                SizedBox(
                  width: cardWidth,
                  child: BookCard(
                    book: book,
                    width: cardWidth,
                    onTap: () => onTap(book),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class BookListTile extends StatelessWidget {
  const BookListTile({
    super.key,
    required this.book,
    this.onTap,
    this.showFavorite = true,
    this.trailing,
    this.margin = const EdgeInsets.symmetric(horizontal: 20),
    this.subtitleOverride,
  });

  final Book book;
  final VoidCallback? onTap;
  final bool showFavorite;
  final Widget? trailing;
  final EdgeInsetsGeometry margin;
  final String? subtitleOverride;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final controller = LibraryScope.of(context);
    final favorite = controller.isFavorite(book.id);
    final completed = controller.isCompleted(book.id);
    final meta = subtitleOverride ??
        (book.isAudio
            ? '${formatListenLength(book.listenSeconds)} • ${book.chapters.length} حلقات'
            : '${formatReadingMinutes(book.readingMinutes)} قراءة • ${book.chapters.length} فصول');

    return Padding(
      padding: margin,
      child: Material(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                BookCover(
                  book: book,
                  width: 58,
                  height: 82,
                  radius: 12,
                  showShadow: false,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${book.category.emoji} ${book.category.label}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            book.isAudio
                                ? (book.kind == BookKind.podcast
                                    ? Icons.podcasts_rounded
                                    : Icons.headphones_rounded)
                                : Icons.menu_book_rounded,
                            size: 13,
                            color: colors.onSurfaceVariant,
                          ),
                          if (completed) ...[
                            const SizedBox(width: 5),
                            Icon(
                              Icons.check_circle_rounded,
                              size: 14,
                              color: colors.secondary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                book.rating.toStringAsFixed(1),
                                textDirection: TextDirection.ltr,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            meta,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                if (trailing != null)
                  trailing!
                else if (showFavorite)
                  IconButton(
                    tooltip: favorite
                        ? 'إزالة من المفضلة'
                        : 'إضافة إلى المفضلة',
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      controller.toggleFavorite(book.id);
                    },
                    icon: Icon(
                      favorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: favorite
                          ? colors.tertiary
                          : colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
