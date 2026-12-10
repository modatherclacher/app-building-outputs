import 'package:flutter/foundation.dart';

import 'article.dart';
import 'news_service.dart';

enum NewsStatus { loading, loaded, error }

class NewsController extends ChangeNotifier {
  NewsController({NewsService? service}) : _service = service ?? RssNewsService();

  final NewsService _service;

  NewsStatus status = NewsStatus.loading;
  List<Article> articles = const <Article>[];
  String query = '';
  int selectedFeed = 0;
  bool onlyBookmarks = false;

  final Set<String> _bookmarks = <String>{};

  bool isBookmarked(Article article) => _bookmarks.contains(article.key);

  void toggleBookmark(Article article) {
    if (!_bookmarks.remove(article.key)) {
      _bookmarks.add(article.key);
    }
    notifyListeners();
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void selectFeed(int index) {
    selectedFeed = index;
    notifyListeners();
  }

  void toggleBookmarkFilter() {
    onlyBookmarks = !onlyBookmarks;
    notifyListeners();
  }

  List<Article> get filtered {
    Iterable<Article> list = articles;
    if (selectedFeed > 0 && selectedFeed <= kFeeds.length) {
      final label = kFeeds[selectedFeed - 1].label;
      list = list.where((article) => article.source == label);
    }
    if (onlyBookmarks) {
      list = list.where((article) => _bookmarks.contains(article.key));
    }
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where(
        (article) =>
            article.title.toLowerCase().contains(q) ||
            article.summary.toLowerCase().contains(q) ||
            article.source.toLowerCase().contains(q),
      );
    }
    return list.toList();
  }

  Future<void> refresh() async {
    status = NewsStatus.loading;
    notifyListeners();

    final batches = await Future.wait(
      kFeeds.map((feed) async {
        try {
          return await _service.loadArticles(feed);
        } catch (_) {
          return const <Article>[];
        }
      }),
    );

    final merged = <Article>[];
    final seen = <String>{};
    for (final batch in batches) {
      for (final article in batch) {
        if (seen.add(article.key)) merged.add(article);
      }
    }
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    merged.sort(
      (a, b) => (b.published ?? epoch).compareTo(a.published ?? epoch),
    );

    if (merged.isNotEmpty) articles = merged;
    status = articles.isEmpty ? NewsStatus.error : NewsStatus.loaded;
    notifyListeners();
  }
}
