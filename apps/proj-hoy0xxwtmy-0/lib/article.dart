class Article {
  const Article({
    required this.title,
    required this.summary,
    required this.link,
    required this.source,
    required this.isArabicSource,
    this.published,
  });

  final String title;
  final String summary;
  final String link;
  final String source;
  final bool isArabicSource;
  final DateTime? published;

  String get key => link.isNotEmpty ? link : 'title:${title.toLowerCase()}';

  String get timeAgoLabel {
    final date = published;
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (isArabicSource) {
      if (diff.inMinutes < 1) return 'الآن';
      if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
      if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
      if (diff.inDays < 7) return 'منذ ${diff.inDays} أيام';
    } else {
      if (diff.inMinutes < 1) return 'now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
    }
    return '${date.day}/${date.month}/${date.year}';
  }
}
