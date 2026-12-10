import 'package:flutter/material.dart';

import 'article.dart';
import 'news_controller.dart';

class ArticleDetailScreen extends StatefulWidget {
  const ArticleDetailScreen({
    super.key,
    required this.controller,
    required this.article,
  });

  final NewsController controller;
  final Article article;

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    final bookmarked = widget.controller.isBookmarked(article);
    final scheme = Theme.of(context).colorScheme;
    final dateLabel = article.published == null
        ? article.timeAgoLabel
        : '${article.published!.day}/${article.published!.month}/'
            '${article.published!.year}'
            '${article.timeAgoLabel.isEmpty ? '' : ' · ${article.timeAgoLabel}'}';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(article.source),
          actions: [
            IconButton(
              tooltip: 'حفظ',
              icon: Icon(
                bookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color:
                    bookmarked ? const Color(0xFFC9A227) : scheme.onSurface,
              ),
              onPressed: () {
                setState(() => widget.controller.toggleBookmark(article));
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC9A227).withValues(alpha:0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    article.source,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: scheme.brightness == Brightness.dark
                          ? const Color(0xFFE4C65B)
                          : const Color(0xFF8A6D0F),
                    ),
                  ),
                ),
                const Spacer(),
                if (dateLabel.isNotEmpty)
                  Text(
                    dateLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurface.withValues(alpha:0.55),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              article.title,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800, height: 1.4),
            ),
            const SizedBox(height: 14),
            Container(
              width: 56,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFC9A227),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 18),
            if (article.summary.isEmpty)
              Text(
                'لا يوجد محتوى نصي إضافي لهذا المقال في نشرة RSS الخاصة بالمصدر.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.9,
                  color: scheme.onSurface.withValues(alpha:0.7),
                ),
              )
            else
              Text(
                article.summary,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.9,
                  color: scheme.onSurface.withValues(alpha:0.85),
                ),
              ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.onSurface.withValues(alpha:0.05),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.rss_feed_rounded,
                    size: 18,
                    color: scheme.onSurface.withValues(alpha:0.5),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'يُجلب هذا الملخص مباشرة من نشرة RSS الخاصة بـ ${article.source}.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.6,
                        color: scheme.onSurface.withValues(alpha:0.6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
