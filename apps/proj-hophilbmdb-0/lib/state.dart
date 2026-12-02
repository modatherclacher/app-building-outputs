import 'dart:collection';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// صورة واحدة من Lorem Picsum (عبر https فقط).
@immutable
class Photo {
  const Photo({required this.seed, this.width = 400, this.height = 520});

  /// معرّف فريد للصورة، يُستخدم أيضًا كـ seed لرابط Picsum.
  final String seed;
  final int width;
  final int height;

  String get thumbUrl => 'https://picsum.photos/seed/$seed/$width/$height';

  /// نسخة كبيرة بالحجم الكامل للعرض والتنزيل.
  String get fullUrl => 'https://picsum.photos/seed/$seed/1080/1440';
}

/// حالة التطبيق: المفضلة، الذاكرة المؤقتة للمشاهدة دون إنترنت، والإعدادات.
class AppState extends ChangeNotifier {
  final Set<String> _favorites = LinkedHashSet<String>();
  final Map<String, Uint8List> _offlineCache = <String, Uint8List>{};
  final Map<String, Future<Uint8List>> _inFlight = <String, Future<Uint8List>>{};

  ThemeMode _themeMode = ThemeMode.system;
  int _gridColumns = 2;

  /// المفضلة (مفاتيح الصور).
  UnmodifiableSetView<String> get favoriteSeeds =>
      UnmodifiableSetView<String>(_favorites);

  /// الصور المخزّنة بالبايتات للمشاهدة دون إنترنت.
  Map<String, Uint8List> get offlineCache => _offlineCache;

  int get offlineCount => _offlineCache.length;

  ThemeMode get themeMode => _themeMode;

  int get gridColumns => _gridColumns;

  bool isDownloading(String seed) => _inFlight.containsKey(seed);

  bool isFavorite(String seed) => _favorites.contains(seed);

  bool isCached(String seed) => _offlineCache.containsKey(seed);

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setGridColumns(int columns) {
    if (_gridColumns == columns) return;
    _gridColumns = columns;
    notifyListeners();
  }

  void toggleFavorite(String seed) {
    if (!_favorites.add(seed)) {
      _favorites.remove(seed);
    } else {
      // عند الإضافة نُحمّل الصورة بالحجم الكامل مسبقًا حتى تعمل المفضلة
      // دون إنترنت لاحقًا.
      prefetchOffline(seed);
    }
    notifyListeners();
  }

  /// يُخزّن بايتات الصورة في الذاكرة لعرضها دون إنترنت.
  Future<Uint8List> prefetchOffline(String seed) {
    final cached = _offlineCache[seed];
    if (cached != null) return Future<Uint8List>.value(cached);
    return _inFlight.putIfAbsent(seed, () => _downloadAndCache(seed));
  }

  Future<Uint8List> _downloadAndCache(String seed) async {
    try {
      final bytes = await _downloadBytes(
        'https://picsum.photos/seed/$seed/1080/1440',
      );
      _offlineCache[seed] = bytes;
      notifyListeners();
      return bytes;
    } finally {
      _inFlight.remove(seed);
    }
  }

  /// جلب بايتات صورة من https عبر HttpClient (بدون حزم خارجية).
  Future<Uint8List> _downloadBytes(String url) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
      }
      final builder = BytesBuilder(copy: false);
      await for (final chunk in response) {
        builder.add(chunk);
      }
      return builder.toBytes();
    } finally {
      client.close(force: true);
    }
  }

  void clearOfflineCache() {
    _offlineCache.clear();
    notifyListeners();
  }
}

/// يوفّر [AppState] لشجرة الويدجتس ويعيد البناء عند تغيّرها.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required super.child,
  }) : super(notifier: notifier);

  static AppState of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in tree');
    return scope!.notifier!;
  }
}
