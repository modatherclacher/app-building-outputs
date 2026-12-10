import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import 'article.dart';

class FeedDef {
  const FeedDef(this.label, this.url, {this.isArabic = true});

  final String label;
  final String url;
  final bool isArabic;
}

const List<FeedDef> kFeeds = [
  FeedDef('بي بي سي عربي', 'https://feeds.bbci.co.uk/arabic/rss.xml'),
  FeedDef(
    'الجزيرة',
    'https://www.aljazeera.net/aljazeerarss/a7c186be-1baa-4bd4-9d80-a84db769f779/73d0e1b4-532f-45ef-b135-bfdff8b8cab9',
  ),
  FeedDef('عاجل عربي', 'https://news.google.com/rss?hl=ar&gl=EG&ceid=EG:ar'),
  FeedDef('BBC World', 'https://feeds.bbci.co.uk/news/world/rss.xml', isArabic: false),
  FeedDef('Al Jazeera EN', 'https://www.aljazeera.com/xml/rss/all.xml', isArabic: false),
];

class NewsException implements Exception {
  const NewsException(this.message);

  final String message;

  @override
  String toString() => 'NewsException: $message';
}

abstract class NewsService {
  Future<List<Article>> loadArticles(FeedDef feed);
}

class RssNewsService implements NewsService {
  RssNewsService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<List<Article>> loadArticles(FeedDef feed) async {
    http.Response response;
    try {
      response = await _client
          .get(
            Uri.parse(feed.url),
            headers: const {
              'User-Agent': 'Mozilla/5.0 (compatible; Newsy/1.0)',
              'Accept': 'application/rss+xml, application/xml, text/xml, */*',
            },
          )
          .timeout(const Duration(seconds: 12));
    } catch (_) {
      throw const NewsException('network');
    }
    if (response.statusCode != 200) {
      throw NewsException('HTTP ${response.statusCode}');
    }
    try {
      return parseFeed(response.body, feed);
    } catch (_) {
      throw const NewsException('parse');
    }
  }

  List<Article> parseFeed(String body, FeedDef feed) {
    final document = XmlDocument.parse(body);
    final articles = <Article>[];

    for (final item in document.findAllElements('item')) {
      final title = _clean(item.getElement('title')?.innerText ?? '');
      if (title.isEmpty) continue;
      articles.add(
        Article(
          title: title,
          summary: _stripHtml(item.getElement('description')?.innerText ?? ''),
          link: (item.getElement('link')?.innerText ?? '').trim(),
          source: feed.label,
          isArabicSource: feed.isArabic,
          published: _parseDate(item.getElement('pubDate')?.innerText.trim()),
        ),
      );
    }

    if (articles.isEmpty) {
      for (final entry in document.findAllElements('entry')) {
        final title = _clean(entry.getElement('title')?.innerText ?? '');
        if (title.isEmpty) continue;
        final summaryElement =
            entry.getElement('summary') ?? entry.getElement('content');
        articles.add(
          Article(
            title: title,
            summary: _stripHtml(summaryElement?.innerText ?? ''),
            link: entry.getElement('link')?.getAttribute('href') ?? '',
            source: feed.label,
            isArabicSource: feed.isArabic,
            published: _parseDate(
              (entry.getElement('published') ?? entry.getElement('updated'))
                  ?.innerText
                  .trim(),
            ),
          ),
        );
      }
    }

    if (articles.isEmpty) {
      throw const NewsException('empty feed');
    }
    return articles;
  }

  String _clean(String raw) =>
      _stripHtml(raw).replaceAll(RegExp(r'\s+'), ' ').trim();

  String _stripHtml(String input) {
    var text = input.replaceAll(RegExp(r'<[^>]*>'), ' ');
    const entities = {
      '&lt;': '<',
      '&gt;': '>',
      '&quot;': '"',
      '&#39;': "'",
      '&apos;': "'",
      '&nbsp;': ' ',
      '&laquo;': '«',
      '&raquo;': '»',
      '&amp;': '&',
    };
    for (final entity in entities.entries) {
      text = text.replaceAll(entity.key, entity.value);
    }
    return text.trim();
  }

  DateTime? _parseDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso;
    const months = {
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };
    final match = RegExp(
      r'(\d{1,2})\s+(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\s+(\d{2,4})'
      r'(?:\s+(\d{1,2}):(\d{2})(?::(\d{2})))?',
      caseSensitive: false,
    ).firstMatch(raw);
    if (match == null) return null;
    final month = months[match.group(2)!.toLowerCase()];
    if (month == null) return null;
    var year = int.parse(match.group(3)!);
    if (year < 100) year += 2000;
    return DateTime(
      year,
      month,
      int.parse(match.group(1)!),
      int.tryParse(match.group(4) ?? '') ?? 0,
      int.tryParse(match.group(5) ?? '') ?? 0,
      int.tryParse(match.group(6) ?? '') ?? 0,
    );
  }
}
