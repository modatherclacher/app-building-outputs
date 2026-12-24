import 'package:flutter/material.dart';

import '../models.dart';
import 'book_cover.dart';

double _textScale(BuildContext context) {
  return MediaQuery.textScalerOf(context).scale(1.0).clamp(0.85, 2.0);
}

SliverGridDelegate bookGridDelegate(BuildContext context) {
  final scale = _textScale(context);
  return SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 170,
    mainAxisSpacing: 20,
    crossAxisSpacing: 14,
    mainAxisExtent: 310 + 54 * (scale - 1),
  );
}

double bookStripHeight(BuildContext context, {double itemWidth = 132}) {
  return itemWidth * 1.5 + 20 + 48 * _textScale(context);
}

class BookCard extends StatelessWidget {
  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
    this.onLongPress,
    this.onRemove,
  });

  final Book book;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                BookCover(book: book),
                if (onRemove != null)
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.62),
                      shape: const CircleBorder(),
                      child: Semantics(
                        button: true,
                        label: 'إزالة ${book.title} من الرف',
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onRemove,
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BookStrip extends StatelessWidget {
  const BookStrip({
    super.key,
    required this.books,
    required this.onTap,
    this.onRemove,
    this.itemWidth = 132,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final List<Book> books;
  final ValueChanged<Book> onTap;
  final ValueChanged<Book>? onRemove;
  final double itemWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: bookStripHeight(context, itemWidth: itemWidth),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: books.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final book = books[index];
          final remove = onRemove;
          return SizedBox(
            width: itemWidth,
            child: BookCard(
              book: book,
              onTap: () => onTap(book),
              onRemove: remove == null ? null : () => remove(book),
            ),
          );
        },
      ),
    );
  }
}

class SliverBookGrid extends StatelessWidget {
  const SliverBookGrid({
    super.key,
    required this.books,
    required this.onTap,
    this.onRemove,
    this.padding = const EdgeInsets.fromLTRB(16, 4, 16, 28),
  });

  final List<Book> books;
  final ValueChanged<Book> onTap;
  final ValueChanged<Book>? onRemove;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final remove = onRemove;
    return SliverPadding(
      padding: padding,
      sliver: SliverGrid(
        gridDelegate: bookGridDelegate(context),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final book = books[index];
            return BookCard(
              book: book,
              onTap: () => onTap(book),
              onRemove: remove == null ? null : () => remove(book),
            );
          },
          childCount: books.length,
        ),
      ),
    );
  }
}
