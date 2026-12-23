enum TabStatus { ready, loading, error }

enum PopupOutcome { blocked, opened, limitReached }

sealed class Destination {
  const Destination();

  String get key;
}

class HomeDestination extends Destination {
  const HomeDestination();

  @override
  String get key => 'home';
}

class ArticleDestination extends Destination {
  const ArticleDestination({required this.pageId});

  final String pageId;

  @override
  String get key => 'article:$pageId';
}

class SearchDestination extends Destination {
  const SearchDestination({required this.query});

  final String query;

  @override
  String get key => 'search:${query.trim().toLowerCase()}';
}

sealed class ContentBlock {
  const ContentBlock();
}

class ParagraphBlock extends ContentBlock {
  const ParagraphBlock(this.text);

  final String text;
}

class HeadingBlock extends ContentBlock {
  const HeadingBlock(this.text);

  final String text;
}

class BulletsBlock extends ContentBlock {
  const BulletsBlock(this.items);

  final List<String> items;
}

class CalloutBlock extends ContentBlock {
  const CalloutBlock({
    required this.title,
    required this.text,
    this.emoji,
  });

  final String title;
  final String text;
  final String? emoji;
}

class QuoteBlock extends ContentBlock {
  const QuoteBlock({required this.text, required this.attribution});

  final String text;
  final String attribution;
}

class PopupDemoBlock extends ContentBlock {
  const PopupDemoBlock({required this.label});

  final String label;
}

class WebPage {
  const WebPage({
    required this.id,
    required this.siteName,
    required this.domain,
    required this.path,
    required this.category,
    required this.title,
    required this.summary,
    required this.emoji,
    required this.tone,
    required this.readMinutes,
    required this.publishedLabel,
    required this.blocks,
    this.keywords = const [],
    this.relatedIds = const [],
    this.quickLink = false,
    this.quickLabel = '',
    this.featured = false,
    this.hidden = false,
    this.isPromotion = false,
    this.adsOnLoad = 0,
    this.trackersOnLoad = 0,
  });

  final String id;
  final String siteName;
  final String domain;
  final String path;
  final String category;
  final String title;
  final String summary;
  final String emoji;
  final int tone;
  final int readMinutes;
  final String publishedLabel;
  final List<ContentBlock> blocks;
  final List<String> keywords;
  final List<String> relatedIds;
  final bool quickLink;
  final String quickLabel;
  final bool featured;
  final bool hidden;
  final bool isPromotion;
  final int adsOnLoad;
  final int trackersOnLoad;

  String get displayAddress => '$domain$path';

  String get quickTitle => quickLabel.isEmpty ? title : quickLabel;
}

class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.pageId,
    required this.title,
    required this.siteName,
    required this.category,
    required this.emoji,
    required this.visitedAt,
  });

  final String id;
  final String pageId;
  final String title;
  final String siteName;
  final String category;
  final String emoji;
  final DateTime visitedAt;
}

class BookmarkEntry {
  const BookmarkEntry({required this.pageId, required this.savedAt});

  final String pageId;
  final DateTime savedAt;
}

class BrowserTab {
  BrowserTab({
    required this.id,
    required this.isPrivate,
    required this.destination,
    required this.title,
    required this.addressText,
  });

  final String id;
  final bool isPrivate;

  Destination? destination;
  TabStatus status = TabStatus.ready;
  double progress = 0;
  String title;
  String addressText;

  int adsBlocked = 0;
  int trackersBlocked = 0;
  int popupsBlocked = 0;

  String? errorRawInput;
  String? errorDisplayAddress;

  final List<Destination> backStack = [];
  final List<Destination> forwardStack = [];

  int get blockedOnTab => adsBlocked + trackersBlocked + popupsBlocked;
}

class ResolvedInput {
  const ResolvedInput.destination(this.destination, this.displayAddress)
      : isFailure = false;

  const ResolvedInput.failure(this.displayAddress)
      : destination = null,
        isFailure = true;

  final Destination? destination;
  final String displayAddress;
  final bool isFailure;
}
