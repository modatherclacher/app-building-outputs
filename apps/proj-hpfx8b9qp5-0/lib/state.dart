import 'package:flutter/material.dart';

import 'data.dart';
import 'models.dart';

class NewsState extends ChangeNotifier {
  NewsState({List<NewsSource>? sources, List<NewsArticle>? articles})
      : _sources = List<NewsSource>.unmodifiable(sources ?? seedSources),
        _articles = List<NewsArticle>.unmodifiable(articles ?? seedArticles) {
    _enabledSourceIds.addAll(_sources.map((source) => source.id));
  }

  static const List<double> readerFontSizes = [17.0, 19.0, 21.0];

  final List<NewsSource> _sources;
  final List<NewsArticle> _articles;
  final Set<String> _enabledSourceIds = <String>{};
  final List<String> _savedOrder = <String>[];
  final Set<String> _readIds = <String>{};

  NewsCategory? _selectedCategory;
  int _readerSizeIndex = 1;
  bool _comfortable = false;
  ThemeMode _themeMode = ThemeMode.system;

  List<NewsSource> get sources => _sources;

  List<NewsArticle> get allArticles => _articles;

  List<NewsSource> get enabledSources => _sources
      .where((source) => _enabledSourceIds.contains(source.id))
      .toList();

  List<NewsArticle> get enabledArticles {
    final list = _articles
        .where((article) => _enabledSourceIds.contains(article.sourceId))
        .toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));
    return list;
  }

  List<NewsArticle> get visibleArticles {
    final category = _selectedCategory;
    final list = enabledArticles;
    if (category == null) return list;
    return list.where((article) => article.category == category).toList();
  }

  NewsArticle? get leadArticle {
    final list = enabledArticles;
    return list.isEmpty ? null : list.first;
  }

  List<NewsArticle> get savedArticles {
    final list = <NewsArticle>[];
    for (final id in _savedOrder) {
      final article = articleFor(id);
      if (article != null) list.add(article);
    }
    return list;
  }

  int get savedCount => savedArticles.length;

  int get readCount => _readIds.length;

  NewsCategory? get selectedCategory => _selectedCategory;

  int get readerSizeIndex => _readerSizeIndex;

  double get readerFontSize => readerFontSizes[_readerSizeIndex];

  bool get canIncreaseReaderSize =>
      _readerSizeIndex < readerFontSizes.length - 1;

  bool get canDecreaseReaderSize => _readerSizeIndex > 0;

  bool get comfortable => _comfortable;

  ThemeMode get themeMode => _themeMode;

  NewsSource sourceFor(String id) {
    for (final source in _sources) {
      if (source.id == id) return source;
    }
    return _sources.first;
  }

  NewsArticle? articleFor(String id) {
    for (final article in _articles) {
      if (article.id == id) return article;
    }
    return null;
  }

  int articleCountForSource(String sourceId) {
    return _articles.where((article) => article.sourceId == sourceId).length;
  }

  bool isSourceEnabled(String id) => _enabledSourceIds.contains(id);

  bool isSaved(String id) => _savedOrder.contains(id);

  bool isRead(String id) => _readIds.contains(id);

  void setCategory(NewsCategory? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void toggleSource(String id) {
    if (!_enabledSourceIds.remove(id)) {
      _enabledSourceIds.add(id);
    }
    notifyListeners();
  }

  void toggleSaved(String id) {
    if (!_savedOrder.remove(id)) {
      _savedOrder.insert(0, id);
    }
    notifyListeners();
  }

  void markRead(String id) {
    if (articleFor(id) == null) return;
    if (_readIds.add(id)) {
      notifyListeners();
    }
  }

  void setReaderSizeIndex(int value) {
    final next = value.clamp(0, readerFontSizes.length - 1).toInt();
    if (next == _readerSizeIndex) return;
    _readerSizeIndex = next;
    notifyListeners();
  }

  void increaseReaderSize() => setReaderSizeIndex(_readerSizeIndex + 1);

  void decreaseReaderSize() => setReaderSizeIndex(_readerSizeIndex - 1);

  void setComfortable(bool value) {
    if (_comfortable == value) return;
    _comfortable = value;
    notifyListeners();
  }

  void toggleComfortable() => setComfortable(!_comfortable);

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }
}
