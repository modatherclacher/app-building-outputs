String newId(String prefix) {
  final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  return '$prefix$stamp';
}

class AppItem {
  const AppItem({
    required this.id,
    required this.emoji,
    required this.title,
    required this.subtitle,
  });

  final String id;
  final String emoji;
  final String title;
  final String subtitle;

  Map<String, dynamic> toJson() => {
        'id': id,
        'emoji': emoji,
        'title': title,
        'subtitle': subtitle,
      };

  factory AppItem.fromJson(Map<String, dynamic> json) {
    return AppItem(
      id: json['id'] as String? ?? newId('i'),
      emoji: json['emoji'] as String? ?? '✨',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
    );
  }
}

class Project {
  const Project({
    required this.id,
    required this.templateId,
    required this.appName,
    required this.tagline,
    required this.buttonLabel,
    required this.colorValue,
    required this.items,
    required this.updatedAt,
  });

  final String id;
  final String templateId;
  final String appName;
  final String tagline;
  final String buttonLabel;
  final int colorValue;
  final List<AppItem> items;
  final DateTime updatedAt;

  Project copyWith({
    String? appName,
    String? tagline,
    String? buttonLabel,
    int? colorValue,
    List<AppItem>? items,
    DateTime? updatedAt,
  }) {
    return Project(
      id: id,
      templateId: templateId,
      appName: appName ?? this.appName,
      tagline: tagline ?? this.tagline,
      buttonLabel: buttonLabel ?? this.buttonLabel,
      colorValue: colorValue ?? this.colorValue,
      items: items ?? this.items,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'templateId': templateId,
        'appName': appName,
        'tagline': tagline,
        'buttonLabel': buttonLabel,
        'colorValue': colorValue,
        'items': items.map((item) => item.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Project.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = <AppItem>[];
    if (rawItems is List) {
      for (final entry in rawItems) {
        if (entry is Map) {
          items.add(AppItem.fromJson(Map<String, dynamic>.from(entry)));
        }
      }
    }
    return Project(
      id: json['id'] as String? ?? newId('p'),
      templateId: json['templateId'] as String? ?? 'store',
      appName: json['appName'] as String? ?? 'تطبيقي',
      tagline: json['tagline'] as String? ?? '',
      buttonLabel: json['buttonLabel'] as String? ?? 'ابدأ الآن',
      colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFF5B4BD6,
      items: items,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
