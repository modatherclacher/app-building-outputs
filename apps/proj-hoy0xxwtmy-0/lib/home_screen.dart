import 'package:flutter/material.dart';

import 'article.dart';
import 'article_card.dart';
import 'article_detail_screen.dart';
import 'news_controller.dart';
import 'news_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.service});

  final NewsService? service;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final NewsController _controller;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = NewsController(service: widget.service);
    _controller.addListener(_onControllerChanged);
    _controller.refresh();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onControllerChanged() => setState(() {});

  void _openArticle(Article article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArticleDetailScreen(
          controller: _controller,
          article: article,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final articles = _controller.filtered;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: _controller.refresh,
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 132,
                flexibleSpace: FlexibleSpaceBar(
                  background: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: const [
                          Color(0xFF1B3A6B),
                          Color(0xFF0D1F3C),
                        ],
                      ),
                    ),
                    child: const Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 14),
                        child: Text(
                          'عناوين موثوقة من مصادر RSS · بلا مفاتيح API',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                title: const Text(
                  'نيوزي · Newsy',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                centerTitle: true,
                actions: [
                  IconButton(
                    tooltip: 'تحديث',
                    icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                    onPressed: _controller.refresh,
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'آخر الأخبار',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'مرر للأسفل للتحديث، أو اختر مصدراً من القائمة',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurface.withValues(alpha:0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _controller.setQuery,
                    decoration: InputDecoration(
                      hintText: 'ابحث في الأخبار…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: scheme.onSurface.withValues(alpha:0.05),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _buildChips()),
              if (_controller.status == NewsStatus.loading &&
                  _controller.articles.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: SkeletonCard(),
                      ),
                      childCount: 5,
                    ),
                  ),
                )
              else if (_controller.status == NewsStatus.error)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _StatusView(
                    icon: Icons.wifi_off_rounded,
                    title: 'تعذّر تحميل الأخبار',
                    message: 'تحقق من اتصالك بالإنترنت ثم أعد المحاولة.',
                    actionLabel: 'إعادة المحاولة',
                    onAction: _controller.refresh,
                  ),
                )
              else if (articles.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _StatusView(
                    icon: _controller.onlyBookmarks
                        ? Icons.bookmarks_rounded
                        : Icons.search_off_rounded,
                    title: _controller.onlyBookmarks
                        ? 'لا توجد مقالات محفوظة بعد'
                        : 'لا توجد نتائج مطابقة',
                    message: _controller.onlyBookmarks
                        ? 'اضغط على أيقونة الحفظ في أي مقال لإضافته هنا.'
                        : 'جرّب كلمة بحث أخرى أو اختر مصدراً مختلفاً.',
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  sliver: SliverList.separated(
                    itemCount: articles.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final article = articles[index];
                      return ArticleCard(
                        article: article,
                        bookmarked: _controller.isBookmarked(article),
                        onToggleBookmark: () =>
                            _controller.toggleBookmark(article),
                        onTap: () => _openArticle(article),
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

  Widget _buildChips() {
    final options = <String>['الكل', for (final feed in kFeeds) feed.label];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: options.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == options.length) {
            return FilterChip(
              label: const Text('المحفوظات'),
              avatar: const Icon(Icons.bookmarks_rounded, size: 18),
              selected: _controller.onlyBookmarks,
              onSelected: (_) => _controller.toggleBookmarkFilter(),
            );
          }
          return ChoiceChip(
            label: Text(options[index]),
            selected: _controller.selectedFeed == index,
            onSelected: (_) => _controller.selectFeed(index),
          );
        },
      ),
    );
  }
}

class _StatusView extends StatelessWidget {
  const _StatusView({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 72, color: scheme.primary.withValues(alpha:0.6)),
          const SizedBox(height: 18),
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              fontSize: 14,
              height: 1.7,
              color: scheme.onSurface.withValues(alpha:0.6),
            ),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
