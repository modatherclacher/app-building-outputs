import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../state/app_state.dart';

class ReaderSettingsPanel extends StatelessWidget {
  const ReaderSettingsPanel({
    super.key,
    required this.state,
    this.previewText = '«الكتابُ أنيسٌ لا يَمَلّ، وجليسٌ لا يَغتاب، ونافذةٌ لا تُغلَق أمام الضوء.»',
  });

  final AppState state;
  final String previewText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final readerTheme = state.readerTheme;
    final previewStyle = TextStyle(
      fontSize: state.readerFontSize,
      height: state.readerLineHeight,
      fontFamily: state.readerFont.family,
      color: readerTheme.textColor,
      fontWeight: FontWeight.w500,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: readerTheme.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          child: Text(
            previewText,
            textAlign: TextAlign.start,
            style: previewStyle,
          ),
        ),
        const SizedBox(height: 18),
        _SettingLabel(
          icon: Icons.format_size_rounded,
          label: 'حجم الخط',
          value: arDigits(state.readerFontSize.round().toString()),
        ),
        Slider(
          value: state.readerFontSize.clamp(16.0, 34.0),
          min: 16,
          max: 34,
          divisions: 18,
          label: arDigits(state.readerFontSize.round().toString()),
          onChanged: state.setReaderFontSize,
        ),
        _SettingLabel(
          icon: Icons.format_line_spacing_rounded,
          label: 'تباعد الأسطر',
          value: arDigits(
            state.readerLineHeight.toStringAsFixed(1).replaceAll('.', '٫'),
          ),
        ),
        Slider(
          value: state.readerLineHeight.clamp(1.6, 2.6),
          min: 1.6,
          max: 2.6,
          divisions: 10,
          label: arDigits(
            state.readerLineHeight.toStringAsFixed(1).replaceAll('.', '٫'),
          ),
          onChanged: state.setReaderLineHeight,
        ),
        const SizedBox(height: 8),
        Text('نوع الخط', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final font in ReaderFont.values)
              ChoiceChip(
                label: Text(font.label),
                selected: state.readerFont == font,
                onSelected: (_) => state.setReaderFont(font),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Text('خلفية القراءة', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final readerThemeOption in ReaderTheme.values)
              ChoiceChip(
                avatar: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: readerThemeOption.background,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: readerThemeOption.accentColor.withValues(alpha: 0.9),
                    ),
                  ),
                ),
                label: Text(readerThemeOption.label),
                selected: readerTheme == readerThemeOption,
                onSelected: (_) => state.setReaderTheme(readerThemeOption),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: state.resetReaderSettings,
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('استعادة الإعدادات الافتراضية'),
          ),
        ),
      ],
    );
  }
}

class _SettingLabel extends StatelessWidget {
  const _SettingLabel({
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
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: theme.textTheme.titleSmall)),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
