import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../format.dart';
import '../models.dart';
import '../state/scopes.dart';
import 'common.dart';

Future<void> showReaderSettingsSheet(BuildContext context) {
  return showDetentSheet<void>(
    context,
    initialSize: 0.86,
    minSize: 0.55,
    maxSize: 0.95,
    builder: (sheetContext, scrollController) {
      return _ReaderSettingsContent(scrollController: scrollController);
    },
  );
}

class _ReaderSettingsContent extends StatelessWidget {
  const _ReaderSettingsContent({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final controller = LibraryScope.of(context);
    final settings = controller.readerSettings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final previewSize = math.min(settings.fontSize, 27.0);

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('إعدادات القراءة', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    'اضبط النص كما يريح عينيك',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                HapticFeedback.selectionClick();
                controller.resetReaderSettings();
              },
              child: const Text('إعادة الضبط'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: settings.theme.background,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: settings.theme == ReaderTheme.warm
                  ? const Color(0xFFD9CCB8)
                  : colors.outlineVariant,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'معاينة مباشرة',
                style: TextStyle(
                  color: settings.theme.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'نقرأ لنعيش أكثر من حياة، ولنرى العالم بعيون لم نلتقِ بها بعد.',
                textDirection: TextDirection.rtl,
                textAlign:
                    settings.justify ? TextAlign.justify : TextAlign.start,
                style: TextStyle(
                  color: settings.theme.foreground,
                  fontSize: previewSize,
                  height: settings.lineHeight,
                  fontWeight: FontWeight.w500,
                  fontFamilyFallback: settings.font.fallback.isEmpty
                      ? null
                      : settings.font.fallback,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _SettingLabel(
          title: 'حجم الخط',
          value: arDigits(settings.fontSize.round()),
        ),
        Row(
          children: [
            IconButton(
              tooltip: 'تصغير الخط',
              onPressed: settings.fontSize <= 15
                  ? null
                  : () => controller.setReaderFontSize(settings.fontSize - 1),
              icon: const Icon(Icons.remove_rounded),
            ),
            Expanded(
              child: Slider(
                value: settings.fontSize.clamp(15, 34).toDouble(),
                min: 15,
                max: 34,
                divisions: 19,
                label: arDigits(settings.fontSize.round()),
                onChanged: (value) {
                  HapticFeedback.selectionClick();
                  controller.setReaderFontSize(value);
                },
              ),
            ),
            IconButton(
              tooltip: 'تكبير الخط',
              onPressed: settings.fontSize >= 34
                  ? null
                  : () => controller.setReaderFontSize(settings.fontSize + 1),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _SettingLabel(
          title: 'تباعد الأسطر',
          value: settings.lineHeight.toStringAsFixed(1),
        ),
        Slider(
          value: settings.lineHeight.clamp(1.4, 2.5).toDouble(),
          min: 1.4,
          max: 2.5,
          divisions: 11,
          label: settings.lineHeight.toStringAsFixed(1),
          onChanged: (value) {
            HapticFeedback.selectionClick();
            controller.setReaderLineHeight(value);
          },
        ),
        const SizedBox(height: 14),
        const _SettingLabel(title: 'نوع الخط'),
        const SizedBox(height: 10),
        SegmentedButton<ReaderFont>(
          showSelectedIcon: false,
          segments: [
            for (final font in ReaderFont.values)
              ButtonSegment<ReaderFont>(
                value: font,
                label: Text(
                  font.label,
                  style: TextStyle(
                    fontFamilyFallback:
                        font.fallback.isEmpty ? null : font.fallback,
                  ),
                ),
              ),
          ],
          selected: {settings.font},
          onSelectionChanged: (selection) {
            HapticFeedback.selectionClick();
            controller.setReaderFont(selection.first);
          },
        ),
        const SizedBox(height: 22),
        const _SettingLabel(title: 'مظهر القراءة'),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < ReaderTheme.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _ReaderThemeTile(
                  readerTheme: ReaderTheme.values[i],
                  selected: settings.theme == ReaderTheme.values[i],
                  onTap: () {
                    HapticFeedback.selectionClick();
                    controller.setReaderTheme(ReaderTheme.values[i]);
                  },
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 22),
        const _SettingLabel(title: 'محاذاة النص'),
        const SizedBox(height: 10),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: true,
              icon: Icon(Icons.format_align_justify_rounded, size: 18),
              label: Text('ضبط'),
            ),
            ButtonSegment(
              value: false,
              icon: Icon(Icons.format_align_right_rounded, size: 18),
              label: Text('طبيعي'),
            ),
          ],
          selected: {settings.justify},
          onSelectionChanged: (selection) {
            HapticFeedback.selectionClick();
            controller.setReaderJustify(selection.first);
          },
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 19,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'تُحفظ إعداداتك خلال الجلسة، ويُستأنف القراءة من آخر موضع وصلت إليه تلقائيًا.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingLabel extends StatelessWidget {
  const _SettingLabel({required this.title, this.value});

  final String title;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (value != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              value!,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }
}

class _ReaderThemeTile extends StatelessWidget {
  const _ReaderThemeTile({
    required this.readerTheme,
    required this.selected,
    required this.onTap,
  });

  final ReaderTheme readerTheme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: readerTheme.background,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 88,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 2.4 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'أ',
                style: TextStyle(
                  color: readerTheme.foreground,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                readerTheme.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: readerTheme.foreground,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
