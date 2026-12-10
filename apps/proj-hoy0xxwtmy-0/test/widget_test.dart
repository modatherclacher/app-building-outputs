import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:newsy/article.dart';
import 'package:newsy/main.dart';
import 'package:newsy/news_service.dart';

class _FakeNewsService implements NewsService {
  const _FakeNewsService();

  @override
  Future<List<Article>> loadArticles(FeedDef feed) async {
    return const <Article>[
      Article(
        title: 'خبر تجريبي عربي',
        summary: 'هذا ملخص تجريبي بالعربية.',
        link: 'https://example.com/arabic',
        source: 'بي بي سي عربي',
        isArabicSource: true,
      ),
      Article(
        title: 'Sample English headline',
        summary: 'A short summary for testing.',
        link: 'https://example.com/english',
        source: 'BBC World',
        isArabicSource: false,
      ),
    ];
  }
}

void main() {
  testWidgets('Newsy renders the headline feed', (WidgetTester tester) async {
    await tester.pumpWidget(const NewsyApp(service: _FakeNewsService()));
    await tester.pumpAndSettle();

    expect(find.text('نيوزي · Newsy'), findsOneWidget);
    expect(find.text('خبر تجريبي عربي'), findsOneWidget);
    expect(find.text('Sample English headline'), findsOneWidget);
    expect(find.byType(Card), findsWidgets);
  });
}
