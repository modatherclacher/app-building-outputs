import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state.dart';
import '../widgets.dart';
import 'reader_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key, required this.state, required this.onExplore});

  final NewsState state;
  final VoidCallback onExplore;

  void _openArticle(BuildContext context, String articleId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReaderScreen(state: state, articleId: articleId),
      ),
    );
  }

  void _remove(BuildContext context, NewsArticle article) {
    if (!state.isSaved(article.id)) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    state.toggleSaved(article.id);
    messenger.showSnackBar(
      SnackBar(
        content: const Text('أُزيلت القصة من المحفوظات'),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () {
            HapticFeedback.selectionClick();
            state.toggleSaved(article.id);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final saved = state.savedArticles;

    return CustomScrollView(
      key: const PageStorageKey<String>('saved-scroll'),
      slivers: [
        SliverToBoxAdapter(
          child: PageWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'المحفوظات',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontSize: 30,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (saved.isNotEmpty) _CountPill(count: saved.length),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'كل ما حفظته للرجوع إليه وقت ما تشاء.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (saved.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: PageWidth(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Center(
                  child: EditorialEmptyState(
                    icon: Icons.bookmark_border_rounded,
                    title: 'لا شيء محفوظ بعد',
                    message:
                        'اضغط على علامة الحفظ في أي قصة، وستجدها هنا لتعود إليها وقت ما تشاء.',
                    ctaLabel: 'تصفّح موجز اليوم',
                    ctaIcon: Icons.auto_stories_rounded,
                    onCta: onExplore,
                  ),
                ),
              ),
            ),
          )
        else ...[
          const SliverToBoxAdapter(child: SizedBox(height: 18)),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final article = saved[index];
              return PageWidth(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: StoryCard(
                    state: state,
                    article: article,
                    onOpen: () => _openArticle(context, article.id),
                    onBookmarkToggle: () => _remove(context, article),
                  ),
                ),
              );
            }, childCount: saved.length),
          ),
          SliverToBoxAdapter(
            child: PageWidth(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                child: Text(
                  'اضغط على علامة الحفظ للإزالة في أي وقت.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        storyCountLabel(count),
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w800,
          height: 1.35,
        ),
      ),
    );
  }
}
