import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'catalog.dart';
import 'models.dart';

class FastBrowserController extends ChangeNotifier {
  FastBrowserController() {
    _appendFreshTab(isPrivate: false);
  }

  static const int maxTabs = 12;
  static const int _maxStack = 50;
  static const int _maxHistory = 200;
  static const Duration _tick = Duration(milliseconds: 80);
  static const double _step = 0.17;

  final List<BrowserTab> _tabs = [];
  final List<HistoryEntry> _history = [];
  final List<BookmarkEntry> _bookmarks = [];

  final Map<String, Timer> _timers = {};
  final Map<String, _LoadRequest> _requests = {};

  String _activeTabId = '';
  int _tabSeq = 0;
  int _visitSeq = 0;

  bool _blockAds = true;
  bool _blockPopups = true;
  ThemeMode _themeMode = ThemeMode.system;

  int _totalAds = 0;
  int _totalTrackers = 0;
  int _totalPopups = 0;

  List<BrowserTab> get tabs => UnmodifiableListView(_tabs);

  List<HistoryEntry> get history => UnmodifiableListView(_history);

  List<BookmarkEntry> get bookmarks => UnmodifiableListView(_bookmarks);

  bool get blockAds => _blockAds;

  bool get blockPopups => _blockPopups;

  ThemeMode get themeMode => _themeMode;

  int get totalAdsBlocked => _totalAds;

  int get trackersBlocked => _totalTrackers;

  int get totalPopupsBlocked => _totalPopups;

  int get totalBlocked => _totalAds + _totalTrackers + _totalPopups;

  String get activeTabId => _activeTabId;

  BrowserTab get activeTab {
    for (final tab in _tabs) {
      if (tab.id == _activeTabId) return tab;
    }
    return _tabs.first;
  }

  bool get hasPrivateTabs => _tabs.any((tab) => tab.isPrivate);

  bool canGoBack(BrowserTab tab) {
    return tab.status == TabStatus.loading ||
        tab.status == TabStatus.error ||
        tab.backStack.isNotEmpty;
  }

  bool canGoForward(BrowserTab tab) {
    return tab.status == TabStatus.ready && tab.forwardStack.isNotEmpty;
  }

  bool isBookmarked(String pageId) {
    return _bookmarks.any((entry) => entry.pageId == pageId);
  }

  BrowserTab? _findTab(String id) {
    for (final tab in _tabs) {
      if (tab.id == id) return tab;
    }
    return null;
  }

  BrowserTab _appendFreshTab({required bool isPrivate}) {
    final tab = BrowserTab(
      id: 'tab-${++_tabSeq}',
      isPrivate: isPrivate,
      destination: const HomeDestination(),
      title: 'New tab',
      addressText: '',
    );
    _tabs.add(tab);
    _activeTabId = tab.id;
    return tab;
  }

  BrowserTab? newTab({bool isPrivate = false}) {
    if (_tabs.length >= maxTabs) return null;
    final tab = _appendFreshTab(isPrivate: isPrivate);
    notifyListeners();
    return tab;
  }

  void selectTab(String id) {
    if (_activeTabId == id || _findTab(id) == null) return;
    _activeTabId = id;
    notifyListeners();
  }

  void closeTab(String id) {
    final index = _tabs.indexWhere((tab) => tab.id == id);
    if (index == -1) return;
    _cancelPending(id);
    _tabs.removeAt(index);
    if (_tabs.isEmpty) {
      _appendFreshTab(isPrivate: false);
    } else if (_activeTabId == id) {
      _activeTabId = _tabs[math.min(index, _tabs.length - 1)].id;
    }
    notifyListeners();
  }

  void closePrivateTabs() {
    if (!hasPrivateTabs) return;
    for (final tab in _tabs.where((tab) => tab.isPrivate).toList()) {
      _cancelPending(tab.id);
    }
    _tabs.removeWhere((tab) => tab.isPrivate);
    if (_tabs.isEmpty) {
      _appendFreshTab(isPrivate: false);
    } else if (!_tabs.any((tab) => tab.id == _activeTabId)) {
      _activeTabId = _tabs.last.id;
    }
    notifyListeners();
  }

  bool addBookmark(String pageId) {
    if (isBookmarked(pageId) || PageCatalog.byId(pageId) == null) return false;
    _bookmarks.insert(
      0,
      BookmarkEntry(pageId: pageId, savedAt: DateTime.now()),
    );
    notifyListeners();
    return true;
  }

  BookmarkEntry? removeBookmark(String pageId) {
    final index = _bookmarks.indexWhere((entry) => entry.pageId == pageId);
    if (index == -1) return null;
    final removed = _bookmarks.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreBookmark(BookmarkEntry entry) {
    if (isBookmarked(entry.pageId)) return;
    _bookmarks.add(entry);
    _bookmarks.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    notifyListeners();
  }

  void removeHistoryEntry(String id) {
    final before = _history.length;
    _history.removeWhere((entry) => entry.id == id);
    if (_history.length != before) notifyListeners();
  }

  void clearHistory() {
    if (_history.isEmpty) return;
    _history.clear();
    notifyListeners();
  }

  void clearBrowsingData() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _requests.clear();
    _tabs.clear();
    _history.clear();
    _bookmarks.clear();
    _totalAds = 0;
    _totalTrackers = 0;
    _totalPopups = 0;
    _activeTabId = '';
    _appendFreshTab(isPrivate: false);
    notifyListeners();
  }

  void setBlockAds(bool value) {
    if (_blockAds == value) return;
    _blockAds = value;
    notifyListeners();
  }

  void setBlockPopups(bool value) {
    if (_blockPopups == value) return;
    _blockPopups = value;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void submitInput(String tabId, String raw) {
    final tab = _findTab(tabId);
    if (tab == null || raw.trim().isEmpty) return;
    final resolved = _resolveInput(raw);
    if (resolved.destination != null) {
      openDestination(tabId, resolved.destination!);
    } else {
      _startLoad(
        tab,
        _LoadRequest.failure(
          rawInput: raw.trim(),
          displayAddress: resolved.displayAddress.isEmpty
              ? raw.trim()
              : resolved.displayAddress,
        ),
      );
    }
  }

  void openDestination(String tabId, Destination destination) {
    final tab = _findTab(tabId);
    if (tab == null) return;
    if (tab.status == TabStatus.ready &&
        tab.destination?.key == destination.key) {
      reload(tabId);
      return;
    }
    _startLoad(tab, _LoadRequest.navigation(destination));
  }

  void reload(String tabId) {
    final tab = _findTab(tabId);
    if (tab == null || tab.status == TabStatus.error) return;
    final destination = tab.destination;
    if (destination == null) return;
    _startLoad(tab, _LoadRequest.reload(destination));
  }

  void retry(String tabId) {
    final tab = _findTab(tabId);
    if (tab == null) return;
    final raw = tab.errorRawInput;
    if (raw == null || raw.isEmpty) return;
    final resolved = _resolveInput(raw);
    if (resolved.destination != null) {
      _startLoad(tab, _LoadRequest.navigation(resolved.destination!));
    } else {
      _startLoad(
        tab,
        _LoadRequest.failure(
          rawInput: raw,
          displayAddress:
              resolved.displayAddress.isEmpty ? raw : resolved.displayAddress,
        ),
      );
    }
  }

  void searchFromError(String tabId) {
    final tab = _findTab(tabId);
    if (tab == null) return;
    final raw = tab.errorRawInput ?? tab.errorDisplayAddress ?? '';
    final query = _queryFromFailedInput(raw);
    openDestination(tabId, SearchDestination(query: query));
  }

  void cancelLoading(String tabId) {
    final tab = _findTab(tabId);
    if (tab == null || tab.status != TabStatus.loading) return;
    _cancelPending(tab.id);
    _restoreDestination(tab, tab.destination ?? const HomeDestination());
    notifyListeners();
  }

  void goBack(String tabId) {
    final tab = _findTab(tabId);
    if (tab == null) return;
    if (tab.status == TabStatus.error) {
      _restoreDestination(tab, tab.destination ?? const HomeDestination());
      notifyListeners();
      return;
    }
    if (tab.status == TabStatus.loading) {
      _cancelPending(tab.id);
      _restoreDestination(tab, tab.destination ?? const HomeDestination());
      notifyListeners();
      return;
    }
    if (tab.backStack.isEmpty) {
      notifyListeners();
      return;
    }
    final current = tab.destination;
    if (current != null) tab.forwardStack.add(current);
    final previous = tab.backStack.removeLast();
    _restoreDestination(tab, previous);
    notifyListeners();
  }

  void goForward(String tabId) {
    final tab = _findTab(tabId);
    if (tab == null || tab.status != TabStatus.ready) return;
    if (tab.forwardStack.isEmpty) return;
    final current = tab.destination;
    if (current != null) {
      tab.backStack.add(current);
      if (tab.backStack.length > _maxStack) tab.backStack.removeAt(0);
    }
    final next = tab.forwardStack.removeLast();
    _restoreDestination(tab, next);
    notifyListeners();
  }

  void goToStartPage(String tabId) {
    final tab = _findTab(tabId);
    if (tab == null) return;
    const home = HomeDestination();
    final wasLoading = tab.status == TabStatus.loading;
    final wasError = tab.status == TabStatus.error;

    if (wasLoading) _cancelPending(tab.id);

    if (tab.destination?.key == home.key && !wasError) {
      if (wasLoading) {
        _restoreDestination(tab, home);
        notifyListeners();
      }
      return;
    }

    final current = tab.destination;
    if (current != null && current.key != home.key) {
      tab.backStack.add(current);
      if (tab.backStack.length > _maxStack) tab.backStack.removeAt(0);
    }
    tab.forwardStack.clear();
    _restoreDestination(tab, home);
    notifyListeners();
  }

  PopupOutcome triggerPopup(String tabId) {
    final tab = _findTab(tabId);
    if (tab == null) return PopupOutcome.limitReached;
    if (_blockPopups) {
      tab.popupsBlocked += 1;
      _totalPopups += 1;
      notifyListeners();
      return PopupOutcome.blocked;
    }
    final created = newTab(isPrivate: tab.isPrivate);
    if (created == null) return PopupOutcome.limitReached;
    openDestination(
        created.id, const ArticleDestination(pageId: 'partner-offer'));
    return PopupOutcome.opened;
  }

  bool openOfferInNewTab(String sourceTabId) {
    final tab = _findTab(sourceTabId);
    if (tab == null) return false;
    final created = newTab(isPrivate: tab.isPrivate);
    if (created == null) return false;
    openDestination(
        created.id, const ArticleDestination(pageId: 'partner-offer'));
    return true;
  }

  void _startLoad(BrowserTab tab, _LoadRequest request) {
    _cancelPending(tab.id);
    _requests[tab.id] = request;
    tab.status = TabStatus.loading;
    tab.progress = 0;
    final destination = request.destination;
    if (destination != null) {
      tab.title = PageCatalog.titleFor(destination);
      tab.addressText = PageCatalog.addressFor(destination);
    } else {
      tab.title = 'Opening page';
      tab.addressText = request.errorDisplayAddress ?? '';
    }

    _timers[tab.id] = Timer.periodic(_tick, (timer) {
      if (!_tabs.contains(tab) || !identical(_requests[tab.id], request)) {
        timer.cancel();
        return;
      }
      final next = tab.progress + _step;
      if (next >= 0.98) {
        timer.cancel();
        _timers.remove(tab.id);
        _requests.remove(tab.id);
        tab.progress = 1;
        _completeLoad(tab, request);
      } else {
        tab.progress = next;
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void _completeLoad(BrowserTab tab, _LoadRequest request) {
    final destination = request.destination;
    if (destination == null) {
      tab.status = TabStatus.error;
      tab.progress = 0;
      tab.errorRawInput = request.errorRawInput;
      tab.errorDisplayAddress = request.errorDisplayAddress;
      tab.title = 'Page not available';
      tab.addressText = request.errorDisplayAddress ?? '';
      notifyListeners();
      return;
    }

    if (request.pushCurrent) {
      final current = tab.destination;
      if (current != null && current.key != destination.key) {
        tab.backStack.add(current);
        if (tab.backStack.length > _maxStack) tab.backStack.removeAt(0);
      }
    }
    if (request.clearForward) tab.forwardStack.clear();

    if (request.countBlocks) _applyBlocks(tab, destination);
    if (request.recordHistory) _recordVisit(tab, destination);
    _restoreDestination(tab, destination);
    notifyListeners();
  }

  void _restoreDestination(BrowserTab tab, Destination destination) {
    tab.destination = destination;
    tab.status = TabStatus.ready;
    tab.progress = 0;
    tab.errorRawInput = null;
    tab.errorDisplayAddress = null;
    tab.title = PageCatalog.titleFor(destination);
    tab.addressText = PageCatalog.addressFor(destination);
  }

  void _cancelPending(String tabId) {
    _timers.remove(tabId)?.cancel();
    _requests.remove(tabId);
  }

  void _applyBlocks(BrowserTab tab, Destination destination) {
    if (!_blockAds) return;
    final ads = _adsFor(destination);
    final trackers = _trackersFor(destination);
    if (ads > 0) {
      tab.adsBlocked += ads;
      _totalAds += ads;
    }
    if (trackers > 0) {
      tab.trackersBlocked += trackers;
      _totalTrackers += trackers;
    }
  }

  int _adsFor(Destination destination) {
    return switch (destination) {
      HomeDestination() => 0,
      SearchDestination(:final query) =>
        PageCatalog.search(query).isEmpty ? 0 : 1,
      ArticleDestination(:final pageId) =>
        PageCatalog.byId(pageId)?.adsOnLoad ?? 0,
    };
  }

  int _trackersFor(Destination destination) {
    return switch (destination) {
      HomeDestination() => 0,
      SearchDestination(:final query) =>
        PageCatalog.search(query).isEmpty ? 0 : 2,
      ArticleDestination(:final pageId) =>
        PageCatalog.byId(pageId)?.trackersOnLoad ?? 0,
    };
  }

  void _recordVisit(BrowserTab tab, Destination destination) {
    if (tab.isPrivate) return;
    if (destination is! ArticleDestination) return;
    final page = PageCatalog.byId(destination.pageId);
    if (page == null) return;
    _history.insert(
      0,
      HistoryEntry(
        id: 'visit-${++_visitSeq}',
        pageId: page.id,
        title: page.title,
        siteName: page.siteName,
        category: page.category,
        emoji: page.emoji,
        visitedAt: DateTime.now(),
      ),
    );
    if (_history.length > _maxHistory) _history.removeLast();
  }

  ResolvedInput _resolveInput(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return const ResolvedInput.failure('');

    if (trimmed.startsWith('?')) {
      final query = trimmed.substring(1).trim();
      if (query.isEmpty) return ResolvedInput.failure(trimmed);
      return ResolvedInput.destination(SearchDestination(query: query), query);
    }

    var text = trimmed;
    final schemeMatch = RegExp(
      r'^([a-zA-Z][a-zA-Z0-9+.\-]*)://',
    ).firstMatch(text);
    String? scheme;
    if (schemeMatch != null) {
      scheme = schemeMatch.group(1)!.toLowerCase();
      if (scheme != 'http' && scheme != 'https') {
        return ResolvedInput.failure(trimmed);
      }
      text = text.substring(schemeMatch.end);
    } else if (RegExp(
      r'^(javascript|data|file|mailto|tel|about|ftp):',
      caseSensitive: false,
    ).hasMatch(text)) {
      return ResolvedInput.failure(trimmed);
    }

    final hostLike = !text.contains(RegExp(r'\s')) &&
        RegExp(
          r'^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+(:\d+)?([/?#].*)?$',
        ).hasMatch(text);

    if (scheme != null || hostLike) {
      final uri = Uri.tryParse('https://$text');
      if (uri == null || uri.host.isEmpty || !uri.host.contains('.')) {
        return ResolvedInput.failure(text);
      }
      final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
      final path = uri.path.isEmpty ? '/' : uri.path;
      final page = PageCatalog.findByHostPath(host, path) ??
          (path == '/' ? PageCatalog.defaultForHost(host) : null);
      if (page != null) {
        return ResolvedInput.destination(
          ArticleDestination(pageId: page.id),
          page.displayAddress,
        );
      }
      final hostLabel =
          uri.hasPort && uri.port != 443 ? '${uri.host}:${uri.port}' : uri.host;
      return ResolvedInput.failure(
        PageCatalog.displayAddressFor(hostLabel, path),
      );
    }

    var query = text;
    final searchPrefix = RegExp(r'^search\s+', caseSensitive: false);
    if (searchPrefix.hasMatch(query)) {
      query = query.replaceFirst(searchPrefix, '').trim();
      if (query.isEmpty) return ResolvedInput.failure(trimmed);
    }
    return ResolvedInput.destination(SearchDestination(query: query), query);
  }

  String _queryFromFailedInput(String raw) {
    var text = raw.trim();
    text = text.replaceFirst(
      RegExp(r'^[a-zA-Z][a-zA-Z0-9+.\-]*://'),
      '',
    );
    text = text.replaceFirst(RegExp(r'^www\.', caseSensitive: false), '');
    final cut = text.indexOf(RegExp(r'[?#]'));
    if (cut != -1) text = text.substring(0, cut);
    final words = text
        .replaceAll(RegExp(r'[./_:\-]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (words.isEmpty) return 'Design';
    return words;
  }

  @override
  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _requests.clear();
    super.dispose();
  }
}

class _LoadRequest {
  const _LoadRequest._({
    required this.destination,
    required this.errorRawInput,
    required this.errorDisplayAddress,
    required this.pushCurrent,
    required this.clearForward,
    required this.recordHistory,
    required this.countBlocks,
  });

  factory _LoadRequest.navigation(Destination destination) {
    return _LoadRequest._(
      destination: destination,
      errorRawInput: null,
      errorDisplayAddress: null,
      pushCurrent: true,
      clearForward: true,
      recordHistory: true,
      countBlocks: true,
    );
  }

  factory _LoadRequest.reload(Destination destination) {
    return _LoadRequest._(
      destination: destination,
      errorRawInput: null,
      errorDisplayAddress: null,
      pushCurrent: false,
      clearForward: false,
      recordHistory: false,
      countBlocks: false,
    );
  }

  factory _LoadRequest.failure({
    required String rawInput,
    required String displayAddress,
  }) {
    return _LoadRequest._(
      destination: null,
      errorRawInput: rawInput,
      errorDisplayAddress: displayAddress,
      pushCurrent: false,
      clearForward: false,
      recordHistory: false,
      countBlocks: false,
    );
  }

  final Destination? destination;
  final String? errorRawInput;
  final String? errorDisplayAddress;
  final bool pushCurrent;
  final bool clearForward;
  final bool recordHistory;
  final bool countBlocks;
}
