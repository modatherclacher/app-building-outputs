import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/reader_settings_panel.dart';
import 'import_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});

  final AppState state;

  Future<void> _confirmReset(BuildContext context) async {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إعادة ضبط بيانات المكتبة؟'),
        content: Text(
          'سيُحذف تقدّم القراءة والمفضلة والرفوف والتحميلات والكتب المستوردة، وتعود المكتبة إلى حالتها الأصلية مع اختيارات المظهر والقراءة الافتراضية. لا يمكن التراجع عن هذا الإجراء.',
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('إعادة الضبط'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    state.resetLibraryData();
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('تمت إعادة ضبط بيانات المكتبة')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('الإعدادات')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
                children: [
                  const _SectionLabel(
                    icon: Icons.palette_outlined,
                    title: 'المظهر',
                  ),
                  SurfaceBox(
                    radius: 20,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('سمة التطبيق', style: theme.textTheme.titleSmall),
                        const SizedBox(height: 3),
                        Text(
                          'الوضع الليلي الأسود الفاخر هو الأصل في المكتبة، ويمكنك التبديل إلى الوضع النهاري الورقي أو اتباع إعداد النظام متى شئت.',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          selected: {state.themeMode},
                          onSelectionChanged: (selection) {
                            HapticFeedback.selectionClick();
                            state.setThemeMode(selection.first);
                          },
                          segments: const [
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_outlined),
                              label: Text('ليلي'),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto_outlined),
                              label: Text('النظام'),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_outlined),
                              label: Text('نهاري'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const _SectionLabel(
                    icon: Icons.chrome_reader_mode_outlined,
                    title: 'القراءة',
                  ),
                  SurfaceBox(
                    radius: 20,
                    padding: const EdgeInsets.all(14),
                    child: ReaderSettingsPanel(state: state),
                  ),
                  const _SectionLabel(
                    icon: Icons.collections_bookmark_outlined,
                    title: 'مكتبتي',
                  ),
                  SurfaceBox(
                    radius: 20,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        ListTile(
                          leading: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: scheme.primary.withValues(alpha: 0.14),
                            ),
                            child: Icon(
                              Icons.library_add_outlined,
                              color: scheme.primary,
                            ),
                          ),
                          title: const Text('إضافة كتبي'),
                          subtitle: const Text(
                            'PDF و EPUB و TXT — يدعم الملفات الكبيرة دون حدّ للحجم',
                          ),
                          trailing: Icon(
                            Icons.chevron_left_rounded,
                            color: scheme.onSurfaceVariant,
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ImportScreen(state: state),
                              ),
                            );
                          },
                        ),
                        Divider(
                          height: 1,
                          color: scheme.outlineVariant.withValues(alpha: 0.4),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          child: Column(
                            children: [
                              _StatRow(
                                icon: Icons.auto_stories_rounded,
                                label: 'كتب في المكتبة',
                                value: state.importedCount > 0
                                    ? '${arNum(state.totalBooks)} (منها ${arNum(state.importedCount)} مستورد)'
                                    : arNum(state.totalBooks),
                              ),
                              const SizedBox(height: 10),
                              _StatRow(
                                icon: Icons.headphones_rounded,
                                label: 'أعمال صوتية وبودكاست',
                                value: arNum(
                                  state.totalAudioBooks + state.totalPodcasts,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _StatRow(
                                icon: Icons.emoji_events_rounded,
                                label: 'كتب مكتملة',
                                value: arNum(state.completedCount),
                              ),
                              const SizedBox(height: 10),
                              _StatRow(
                                icon: Icons.favorite_rounded,
                                label: 'في المفضلة',
                                value: arNum(state.favoritesCount),
                              ),
                              const SizedBox(height: 10),
                              _StatRow(
                                icon: Icons.collections_bookmark_rounded,
                                label: 'الرفوف',
                                value: arNum(state.shelves.length),
                              ),
                              const SizedBox(height: 10),
                              _StatRow(
                                icon: Icons.download_done_rounded,
                                label: 'محفوظ دون إنترنت',
                                value: arNum(
                                  state.downloadedBooksCount +
                                      state.downloadedAudiosCount,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmReset(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: scheme.error,
                        side: BorderSide(
                          color: scheme.error.withValues(alpha: 0.5),
                        ),
                      ),
                      icon: const Icon(Icons.restart_alt_rounded),
                      label: const Text('إعادة ضبط بيانات المكتبة'),
                    ),
                  ),
                  const _SectionLabel(
                    icon: Icons.info_outline_rounded,
                    title: 'عن التطبيق',
                  ),
                  SurfaceBox(
                    radius: 20,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                gradient: const LinearGradient(
                                  begin: Alignment.topRight,
                                  end: Alignment.bottomLeft,
                                  colors: [
                                    Color(0xFFF6E1AE),
                                    Color(0xFFD9B56A),
                                    Color(0xFF9C7427),
                                  ],
                                ),
                              ),
                              child: const Icon(
                                Icons.auto_stories_rounded,
                                color: Color(0xFF221806),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'مكتبة الأدب العربي',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'الإصدار ١٫٠ • نسخة تجريبية',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'مكتبة عربية تجمع مختارات من روائع الأدب والتراث إلى جانب إصدارات أصلية من المكتبة: قارئ متصل بخطوط وألوان مريحة، ومشغل صوتي تجريبي للكتب الصوتية والبودكاست، ورفوف ومفضلة وتقدم قراءة يُحفظ تلقائيًا، واستيراد كتبك من ملفات PDF و EPUB و TXT.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'المشغل الصوتي تجريبي في هذه النسخة التجريبية (بدون ملفات صوتية حقيقية).',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary),
          ),
        ),
      ],
    );
  }
}
