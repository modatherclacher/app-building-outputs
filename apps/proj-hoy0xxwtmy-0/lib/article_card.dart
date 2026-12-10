import 'package:flutter/material.dart';

import 'article.dart';

class ArticleCard extends StatelessWidget {
  const ArticleCard({
    super.key,
    required this.article,
    required this.bookmarked,
    required this.onToggleBookmark,
    required this.onTap,
  });

  final Article article;
  final bool bookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.onSurface.withValues(alpha:0.08)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC9A227).withValues(alpha:0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      article.source,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: scheme.brightness == Brightness.dark
                            ? const Color(0xFFE4C65B)
                            : const Color(0xFF8A6D0F),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (article.timeAgoLabel.isNotEmpty)
                    Text(
                      article.timeAgoLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurface.withValues(alpha:0.55),
                      ),
                    ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'حفظ',
                    icon: Icon(
                      bookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 20,
                      color: bookmarked
                          ? const Color(0xFFC9A227)
                          : scheme.onSurface.withValues(alpha:0.4),
                    ),
                    onPressed: onToggleBookmark,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                article.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700, height: 1.35),
              ),
              if (article.summary.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  article.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: scheme.onSurface.withValues(alpha:0.65),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 108,
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha:0.06),
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }
}
