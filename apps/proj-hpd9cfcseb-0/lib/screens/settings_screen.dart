import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../scope.dart';
import '../store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = LibraryScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final downloadedBooks =
        store.books.where((book) => store.isBookDownloaded(book.id)).length;
    const fallback = [
      'Noto Naskh Arabic',
      'Amiri',
      'Geeza Pro',
      'Tahoma',
      'Arial',
    ];
    const themeOptions = [
      (ThemeMode.dark, 'داكن', Icons.dark_mode_rounded),
      (ThemeMode.light, 'فاتح', Icons.light_mode_rounded),
      (ThemeMode.system, 'حسب النظام', Icons.brightness_auto_rounded),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          const _SectionTitle('المظهر'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in themeOptions)
                ChoiceChip(
                  avatar: Icon(
                    option.$3,
                    size: 18,
                    color: store.themeMode == option.$1
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  label: Text(option.$2),
                  selected: store.themeMode == option.$1,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    store.setThemeMode(option.$1);
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'الوضع الداكن هو الافتراضي لتجربة قراءة مريحة على خلفية سوداء، ويمكنك التبديل إلى الوضع الفاتح أو اتباع إعداد جهازك.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('القراءة'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('حجم الخط', style: theme.textTheme.titleSmall),
                    const Spacer(),
                    Text(
                      arabicDigits(store.readerFontSize.round()),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: store.readerFontSize.clamp(16, 30),
                  min: 16,
                  max: 30,
                  divisions: 14,
                  label: arabicDigits(store.readerFontSize.round()),
                  onChanged: store.setReaderFontSize,
                ),
                const SizedBox(height: 8),
                Text('نوع الخط', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                SegmentedButton<ReaderFont>(
                  showSelectedIcon: false,
                  segments: [
                    for (final font in ReaderFont.values)
                      ButtonSegment<ReaderFont>(
                        value: font,
                        label: Text(font.label),
                        icon: Icon(
                          font == ReaderFont.naskh
                              ? Icons.menu_book_outlined
                              : Icons.notes_rounded,
                        ),
                      ),
                  ],
                  selected: {store.readerFont},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      HapticFeedback.selectionClick();
                      store.setReaderFont(selection.first);
                    }
                  },
                ),
                const SizedBox(height: 18),
                Text('تباعد الأسطر', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final option in const [
                      (1.6, 'مريح'),
                      (1.9, 'متوسط'),
                      (2.2, 'واسع'),
                    ])
                      ChoiceChip(
                        label: Text(option.$2),
                        selected:
                            (store.readerLineHeight - option.$1).abs() < 0.05,
                        onSelected: (_) => store.setReaderLineHeight(option.$1),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'القراءة الهادئة تبدأ من صفحة مريحة للعين. هذه معاينة مباشرة لإعداداتك داخل الكتب.',
                    textAlign: TextAlign.justify,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: store.readerFont.family,
                      fontFamilyFallback: fallback,
                      fontSize: store.readerFontSize.clamp(16, 24).toDouble(),
                      height: store.readerLineHeight,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('مكتبتك'),
          _InfoTile(
            icon: Icons.menu_book_rounded,
            title: 'الكتب في المكتبة',
            value: '${arabicDigits(store.books.length)} كتاب',
          ),
          const SizedBox(height: 10),
          _InfoTile(
            icon: Icons.download_done_rounded,
            title: 'كتب محفوظة دون اتصال',
            value: arabicDigits(downloadedBooks),
          ),
          const SizedBox(height: 10),
          _InfoTile(
            icon: Icons.person_add_alt_1_rounded,
            title: 'كتب أضفتها بنفسك',
            value: arabicDigits(store.userBooks.length),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('عن التطبيق'),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.auto_stories_rounded,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('مكتبتي', style: theme.textTheme.titleLarge),
                          Text(
                            'My Black Library',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'مكتبة عربية رقمية تجمع مختارات من كلاسيكيات الأدب في الملكية العامة، مع قارئ نصي ومشغل صوتي ورفوف شخصية. صُممت لتكون هادئة ومريحة للعين، وتدعم إضافة كتبك الخاصة.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'الإصدار ١.٠',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: 8),
          Text(
            value,
            style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary),
          ),
        ],
      ),
    );
  }
}
