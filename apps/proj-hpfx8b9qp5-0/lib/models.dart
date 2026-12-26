enum NewsCategory { politics, economy, tech, culture, sport, society }

extension NewsCategoryX on NewsCategory {
  String get label {
    switch (this) {
      case NewsCategory.politics:
        return 'سياسة';
      case NewsCategory.economy:
        return 'اقتصاد';
      case NewsCategory.tech:
        return 'تقنية';
      case NewsCategory.culture:
        return 'ثقافة';
      case NewsCategory.sport:
        return 'رياضة';
      case NewsCategory.society:
        return 'مجتمع';
    }
  }
}

class NewsSource {
  const NewsSource({
    required this.id,
    required this.name,
    required this.tagline,
    required this.emoji,
    required this.focus,
  });

  final String id;
  final String name;
  final String tagline;
  final String emoji;
  final NewsCategory focus;
}

class NewsArticle {
  const NewsArticle({
    required this.id,
    required this.title,
    required this.dek,
    required this.sourceId,
    required this.category,
    required this.emoji,
    required this.readMinutes,
    required this.timeLabel,
    required this.priority,
    required this.paragraphs,
    required this.quote,
    required this.briefPoints,
  });

  final String id;
  final String title;
  final String dek;
  final String sourceId;
  final NewsCategory category;
  final String emoji;
  final int readMinutes;
  final String timeLabel;
  final int priority;
  final List<String> paragraphs;
  final String? quote;
  final List<String> briefPoints;
}
