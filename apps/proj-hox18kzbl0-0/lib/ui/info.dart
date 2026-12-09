import 'package:flutter/material.dart';

import '../state.dart';
import 'widgets.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key, required this.state});
  final AppState state;

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  int _city = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final city = kCities[_city];
    return ScreenPage(
      title: 'الطقس',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: List.generate(kCities.length, (i) {
                return ChoiceChip(
                  label: Text(kCities[i].name),
                  selected: i == _city,
                  onSelected: (_) => setState(() => _city = i),
                );
              }),
            ),
            const SizedBox(height: 20),
            Column(
              children: [
                Text(city.emoji, style: const TextStyle(fontSize: 76)),
                const SizedBox(height: 6),
                Text('${city.temp}°', style: const TextStyle(fontSize: 76, fontWeight: FontWeight.w300)),
                Text(city.condition, style: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(
                  'العليا ${city.hi}° • الدنيا ${city.lo}°',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 22),
            GlassCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _stat('💧', 'الرطوبة', '${city.hum}%'),
                  _stat('🌬️', 'الرياح', '${city.wind} كم/س'),
                  _stat('☀️', 'الأشعة', 'عالية'),
                ],
              ),
            ),
            SectionTitle('التوقعات بالساعة'),
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: SizedBox(
                height: 96,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 8,
                  itemBuilder: (context, i) {
                    final hour = (DateTime.now().hour + i) % 24;
                    final temp = city.temp - (i % 3) + (i > 4 ? 1 : 0);
                    return Container(
                      width: 74,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${two(hour)}:00', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                          Text(city.emoji, style: const TextStyle(fontSize: 24)),
                          Text('$temp°', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            SectionTitle('هذا الأسبوع'),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Column(
                children: kWeekForecast.map((day) {
                  final lo = day.$4;
                  final hi = day.$3;
                  final minLo = 18;
                  final maxHi = 44;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        SizedBox(width: 52, child: Text(day.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
                        Text(day.$2, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 14),
                        Text('$lo°', style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                        Expanded(
                          child: Container(
                            height: 5,
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: FractionallySizedBox(
                                widthFactor: ((hi - lo) / (maxHi - minLo)).clamp(0.2, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4),
                                    gradient: LinearGradient(colors: [scheme.primary, scheme.tertiary]),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Text('$hi°', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String emoji, String label, String value) {
    return Builder(
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            Text(label, style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
          ],
        );
      },
    );
  }
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.state});
  final AppState state;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _visible;
  DateTime _selected = DateTime.now();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visible = DateTime(now.year, now.month);
  }

  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  void _shiftMonth(int delta) {
    setState(() => _visible = DateTime(_visible.year, _visible.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = DateTime.now();
    final firstWeekday = DateTime(_visible.year, _visible.month, 1).weekday % 7;
    final daysInMonth = DateTime(_visible.year, _visible.month + 1, 0).day;
    final dayEvents = widget.state.events.where((e) => _sameDay(e.day, _selected)).toList();

    return ScreenPage(
      title: 'التقويم',
      subtitle: '${kMonths[_visible.month - 1]} ${_visible.year}',
      actions: [
        IconButton(onPressed: () => _shiftMonth(-1), icon: const Icon(Icons.chevron_right_rounded)),
        IconButton(onPressed: () => _shiftMonth(1), icon: const Icon(Icons.chevron_left_rounded)),
      ],
      fab: FloatingActionButton(
        onPressed: () => _addEventDialog(context),
        child: const Icon(Icons.add_rounded),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: kWeekdaysSunFirst
                  .map((d) => Text(d, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: scheme.onSurfaceVariant)))
                  .toList(),
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              childAspectRatio: 1.1,
              children: [
                for (int i = 0; i < firstWeekday; i++) const SizedBox(),
                for (int day = 1; day <= daysInMonth; day++)
                  _dayCell(DateTime(_visible.year, _visible.month, day), day, today, scheme),
              ],
            ),
            SectionTitle('أحداث ${_selected.day} ${kMonths[_selected.month - 1]}'),
            if (dayEvents.isEmpty)
              GlassCard(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text('لا توجد أحداث في هذا اليوم', style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                  ),
                ),
              )
            else
              ...dayEvents.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      child: Row(
                        children: [
                          Text(e.emoji, style: const TextStyle(fontSize: 24)),
                          const SizedBox(width: 12),
                          Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        ],
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _dayCell(DateTime day, int dayNum, DateTime today, ColorScheme scheme) {
    final isToday = _sameDay(day, today);
    final isSelected = _sameDay(day, _selected);
    final hasEvent = widget.state.events.any((e) => _sameDay(e.day, day));
    return GestureDetector(
      onTap: () => setState(() => _selected = day),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected ? scheme.primary : Colors.transparent,
          border: isToday && !isSelected ? Border.all(color: scheme.primary, width: 1.6) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$dayNum',
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                color: isSelected ? Colors.white : scheme.onSurface,
              ),
            ),
            if (hasEvent)
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(shape: BoxShape.circle, color: isSelected ? Colors.white : scheme.primary),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _addEventDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    String emoji = '📌';
    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('حدث جديد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 6,
                children: ['📌', '🎉', '✈️', '🎂', '💼', '☕']
                    .map((e) => GestureDetector(
                          onTap: () => setDialogState(() => emoji = e),
                          child: Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: emoji == e ? Theme.of(dialogContext).colorScheme.primary.withValues(alpha: 0.2) : Colors.transparent,
                            ),
                            child: Text(e, style: const TextStyle(fontSize: 20)),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'عنوان الحدث')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                if (ctrl.text.trim().isNotEmpty) {
                  widget.state.addEvent(_selected, ctrl.text.trim(), emoji);
                }
                Navigator.pop(dialogContext);
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }
}

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ScreenPage(
      title: 'الملاحظات',
      subtitle: '${state.notes.length} ملاحظة',
      fab: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => NoteEditorScreen(state: state, note: null),
        )),
        child: const Icon(Icons.edit_note_rounded),
      ),
      body: state.notes.isEmpty
          ? const EmptyState(emoji: '📝', title: 'لا توجد ملاحظات', subtitle: 'اكتب أول ملاحظة لك بزر الإضافة')
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 90),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.9,
              ),
              itemCount: state.notes.length,
              itemBuilder: (context, i) {
                final note = state.notes[i];
                final scheme = Theme.of(context).colorScheme;
                final tint = hueColor(note.hue, sat: 0.55, light: 0.55);
                return GlassCard(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => NoteEditorScreen(state: state, note: note),
                  )),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 5,
                        decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(4)),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        note.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Text(
                          note.body,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, height: 1.5, color: scheme.onSurfaceVariant),
                        ),
                      ),
                      Text(
                        dateLabel(note.edited),
                        style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, required this.state, required this.note});
  final AppState state;
  final Note? note;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _body;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note?.title ?? '');
    _body = TextEditingController(text: widget.note?.body ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    final body = _body.text.trim();
    if (title.isEmpty && body.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    if (widget.note == null) {
      widget.state.addNote(
        title.isEmpty ? 'بدون عنوان' : title,
        body,
        [45, 190, 280, 330, 20, 140][widget.state.notes.length % 6],
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ScreenPage(
      title: widget.note == null ? 'ملاحظة جديدة' : 'تحرير الملاحظة',
      actions: [
        if (widget.note != null)
          IconButton(
            icon: Icon(Icons.delete_rounded, color: scheme.error),
            onPressed: () {
              widget.state.deleteNote(widget.note!);
              Navigator.of(context).pop();
            },
          ),
        TextButton(onPressed: _save, child: const Text('حفظ')),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              decoration: const InputDecoration(hintText: 'العنوان', fillColor: Colors.transparent),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _body,
              maxLines: 12,
              style: const TextStyle(fontSize: 15, height: 1.7),
              decoration: const InputDecoration(hintText: 'ابدأ الكتابة...', fillColor: Colors.transparent),
            ),
            if (widget.note != null) ...[
              const SizedBox(height: 12),
              Text(
                'آخر تعديل: ${dateLabel(widget.note!.edited)}',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class FilesScreen extends StatelessWidget {
  const FilesScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const categories = [
      (Icons.photo_rounded, 'الصور', '2.1 غيغابايت', 0xF857A6),
      (Icons.movie_rounded, 'الفيديوهات', '12.4 غيغابايت', 0x6C5CE7),
      (Icons.music_note_rounded, 'الموسيقى', '3.3 غيغابايت', 0xF44183),
      (Icons.description_rounded, 'المستندات', '0.8 غيغابايت', 0x00B894),
      (Icons.download_rounded, 'التنزيلات', '5.0 غيغابايت', 0x0984E3),
    ];
    const folders = [
      ('العمل', 24), ('العائلة', 18), ('المشاريع', 9), ('المحفوظات', 31),
    ];

    return ScreenPage(
      title: 'الملفات',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.storage_rounded, color: scheme.primary),
                      const SizedBox(width: 12),
                      const Expanded(child: Text('التخزين الداخلي', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15))),
                      Text('45.2 / 128 غ', style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: 45.2 / 128,
                      minHeight: 8,
                      color: scheme.primary,
                      backgroundColor: scheme.onSurface.withValues(alpha: 0.08),
                    ),
                  ),
                ],
              ),
            ),
            SectionTitle('الفئات'),
            ...categories.map((cat) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: Color(0xFF000000 | cat.$4).withValues(alpha: 0.16),
                          ),
                          child: Icon(cat.$1, color: Color(0xFF000000 | cat.$4), size: 22),
                        ),
                        const SizedBox(width: 14),
                        Text(cat.$2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        const Spacer(),
                        Text(cat.$3, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                        const SizedBox(width: 8),
                        Icon(Icons.chevron_left_rounded, size: 20, color: scheme.onSurfaceVariant),
                      ],
                    ),
                  ),
                )),
            SectionTitle('المجلدات'),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.6,
              children: folders
                  .map((f) => GlassCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Icon(Icons.folder_rounded, color: scheme.primary, size: 30),
                            const SizedBox(width: 12),
                            Expanded(child: Text(f.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
                            Text('${f.$2} عنصر', style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class BrowserScreen extends StatefulWidget {
  const BrowserScreen({super.key, required this.state});
  final AppState state;

  @override
  State<BrowserScreen> createState() => _BrowserScreenState();
}

class _BrowserScreenState extends State<BrowserScreen> {
  String? _openSite;

  static const List<(String, String, int)> _bookmarks = [
    ('الأخبار', '📰', 220),
    ('الرياضة', '⚽', 130),
    ('التسوق', '🛍️', 320),
    ('التعليم', '🎓', 45),
    ('الطقس', '⛅', 190),
    ('الترفيه', '🎬', 280),
  ];

  static const List<String> _suggested = [
    'أفضل 10 تطبيقات للإنتاجية في 2026',
    'كيف تحافظ على بطاريتك لأطول فترة؟',
    'دليل السفر الاقتصادي حول العالم',
    'أخبار التقنية: الذكاء الاصطناعي على هاتفك',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (_openSite != null) {
      return _ArticlePage(
        state: widget.state,
        site: _openSite!,
        onBack: () => setState(() => _openSite = null),
      );
    }
    return ScreenPage(
      title: 'المتصفح',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.lock_rounded, size: 15, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('mobaily://الرئيسية', style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                  ),
                  Icon(Icons.refresh_rounded, size: 19, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.95,
                  children: _bookmarks
                      .map((b) => InkWell(
                            onTap: () => setState(() => _openSite = b.$1),
                            borderRadius: BorderRadius.circular(20),
                            child: Column(
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    gradient: LinearGradient(colors: hueGradient(b.$3)),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(b.$2, style: const TextStyle(fontSize: 26)),
                                ),
                                const SizedBox(height: 7),
                                Text(b.$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ))
                      .toList(),
                ),
                SectionTitle('مقترحات لك'),
                ..._suggested.map((title) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        child: Row(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                gradient: LinearGradient(
                                  colors: [scheme.primary.withValues(alpha: 0.4), scheme.tertiary.withValues(alpha: 0.4)],
                                ),
                              ),
                              child: const Icon(Icons.article_rounded, color: Colors.white),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                                  const SizedBox(height: 4),
                                  Text('منذ ساعة • موبايلي نيوز', style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticlePage extends StatelessWidget {
  const _ArticlePage({required this.state, required this.site, required this.onBack});
  final AppState state;
  final String site;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ScreenPage(
      title: site,
      subtitle: 'mobaily://$site',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
        children: [
          Container(
            height: 170,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [scheme.primary.withValues(alpha: 0.55), scheme.tertiary.withValues(alpha: 0.55)],
              ),
            ),
            alignment: Alignment.center,
            child: const Text('🌐', style: TextStyle(fontSize: 64)),
          ),
          const SizedBox(height: 20),
          Text(
            'مرحبًا بك في قسم $site',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, height: 1.4),
          ),
          const SizedBox(height: 8),
          Text(
            'محتوى تجريبي يعمل دون اتصال — هذا النص للعرض فقط داخل متصفح موبايلي.',
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant, height: 1.6),
          ),
          const SizedBox(height: 18),
          ...List.generate(3, (i) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  'يضم موبايلي كل ما تحتاجه من أدوات يومية في مكان واحد، بتصميم أنيق وتجربة استخدام سلسة. تصفح القسم بحرية واستكشف المواضيع المميزة التي تناسب اهتماماتك اليومية دون الحاجة إلى اتصال بالإنترنت.',
                  style: TextStyle(fontSize: 14, height: 1.8, color: scheme.onSurface.withValues(alpha: 0.8)),
                ),
              )),
          FilledButton.tonalIcon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('العودة إلى الرئيسية'),
          ),
        ],
      ),
    );
  }
}

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key, required this.state});
  final AppState state;

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  double _zoom = 1.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ScreenPage(
      title: 'الخرائط',
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _MapPainter(
                zoom: _zoom,
                street: scheme.onSurface.withValues(alpha: 0.07),
                block: scheme.onSurface.withValues(alpha: 0.03),
                park: hueColor(130, sat: 0.5, light: 0.5),
                water: scheme.primary.withValues(alpha: 0.35),
                accent: scheme.primary,
                label: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 20,
            right: 20,
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, size: 20, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 10),
                  Expanded(child: Text('ابحث عن مكان...', style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant))),
                  Icon(Icons.mic_rounded, size: 20, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
          Positioned(
            left: 20,
            bottom: 30,
            child: Column(
              children: [
                _mapBtn(Icons.add_rounded, () => setState(() => _zoom = (_zoom + 0.25).clamp(0.5, 3.0))),
                const SizedBox(height: 8),
                _mapBtn(Icons.remove_rounded, () => setState(() => _zoom = (_zoom - 0.25).clamp(0.5, 3.0))),
                const SizedBox(height: 8),
                _mapBtn(Icons.my_location_rounded, () => setState(() => _zoom = 1.0)),
              ],
            ),
          ),
          Positioned(
            right: 20,
            bottom: 30,
            left: 90,
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Text('📍', style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('مقهى المشروع', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                        Text('مفتوح حتى 23:00 • 400 متر', style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  FilledButton(onPressed: () {}, child: const Text('اتجاهات')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapBtn(IconData icon, VoidCallback onTap) {
    return Builder(
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return GestureDetector(
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.onSurface.withValues(alpha: 0.06),
              border: Border.all(color: scheme.onSurface.withValues(alpha: 0.08)),
            ),
            child: Icon(icon, size: 20, color: scheme.onSurface),
          ),
        );
      },
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.zoom,
    required this.street,
    required this.block,
    required this.park,
    required this.water,
    required this.accent,
    required this.label,
  });

  final double zoom;
  final Color street;
  final Color block;
  final Color park;
  final Color water;
  final Color accent;
  final Color label;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = block);

    final spacing = 52.0 * zoom;
    final streetPaint = Paint()
      ..color = street
      ..strokeWidth = 2.2;

    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), streetPaint);
    }
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), streetPaint);
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.12, size.height * 0.52, size.width * 0.26, size.height * 0.3),
        const Radius.circular(24),
      ),
      Paint()..color = park.withValues(alpha: 0.4),
    );

    final river = Path()
      ..moveTo(size.width * 0.75, 0)
      ..quadraticBezierTo(size.width * 0.55, size.height * 0.35, size.width * 0.72, size.height * 0.62)
      ..quadraticBezierTo(size.width * 0.9, size.height * 0.9, size.width * 0.7, size.height);
    canvas.drawPath(river, Paint()..color = water..strokeWidth = 16 * zoom..style = PaintingStyle.stroke..strokeCap = StrokeCap.round);

    void marker(double fx, double fy, String emoji) {
      final tp = TextPainter(
        text: TextSpan(text: emoji, style: TextStyle(fontSize: 24 * zoom)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(fx * size.width - tp.width / 2, fy * size.height - tp.height));
    }

    marker(0.3, 0.22, '☕');
    marker(0.62, 0.4, '🏬');
    marker(0.24, 0.66, '🕌');

    final c = Offset(size.width / 2, size.height * 0.45);
    canvas.drawCircle(c, 16 * zoom, Paint()..color = accent.withValues(alpha: 0.2));
    canvas.drawCircle(c, 7, Paint()..color = accent);
    canvas.drawCircle(c, 7, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(_MapPainter oldDelegate) =>
      oldDelegate.zoom != zoom || oldDelegate.street != street;
}
