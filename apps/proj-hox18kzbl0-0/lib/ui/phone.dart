import 'dart:async';

import 'package:flutter/material.dart';

import '../state.dart';
import 'launcher.dart' show openApp;
import 'messages.dart';
import 'widgets.dart';

class PhoneScreen extends StatelessWidget {
  const PhoneScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 3,
      child: ScreenPage(
        title: 'الهاتف',
        body: Column(
          children: [
            TabBar(
              dividerColor: Colors.transparent,
              labelColor: scheme.primary,
              unselectedLabelColor: scheme.onSurfaceVariant,
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: const [
                Tab(text: 'المفضلة'),
                Tab(text: 'السجل'),
                Tab(text: 'لوحة الاتصال'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _FavoritesTab(state: state),
                  _CallLogTab(state: state),
                  _DialpadTab(state: state),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  const _FavoritesTab({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final favorites = state.contacts.where((c) => c.favorite).toList();
    if (favorites.isEmpty) {
      return const EmptyState(emoji: '⭐', title: 'لا توجد مفضلات', subtitle: 'أضف نجمة على جهة اتصال لتظهر هنا');
    }
    return GridView.count(
      crossAxisCount: 3,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
      mainAxisSpacing: 18,
      childAspectRatio: 0.9,
      children: favorites
          .map((c) => Column(
                children: [
                  Avatar(name: c.name, hue: c.hue, size: 64),
                  const SizedBox(height: 8),
                  Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                ],
              ))
          .toList(),
    );
  }
}

class _CallLogTab extends StatelessWidget {
  const _CallLogTab({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: state.callLog.length,
      itemBuilder: (context, i) {
        final call = state.callLog[i];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: Icon(
            call.missed ? Icons.call_received_rounded : Icons.call_made_rounded,
            color: call.missed ? scheme.error : scheme.primary,
          ),
          title: Text(call.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          subtitle: Text('${call.number} • ${call.time}',
              style: TextStyle(fontSize: 12, color: call.missed ? scheme.error : scheme.onSurfaceVariant)),
          trailing: IconButton(
            icon: Icon(Icons.call_rounded, color: scheme.primary),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => InCallScreen(state: state, name: call.name, number: call.number),
            )),
          ),
        );
      },
    );
  }
}

class _DialpadTab extends StatefulWidget {
  const _DialpadTab({required this.state});
  final AppState state;

  @override
  State<_DialpadTab> createState() => _DialpadTabState();
}

class _DialpadTabState extends State<_DialpadTab> {
  String _number = '';

  static const List<(String, String)> _keys = [
    ('1', ''), ('2', 'ABC'), ('3', 'DEF'),
    ('4', 'GHI'), ('5', 'JKL'), ('6', 'MNO'),
    ('7', 'PQRS'), ('8', 'TUV'), ('9', 'WXYZ'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final contact = widget.state.findContact(_number);
    return Column(
      children: [
        const Spacer(),
        Column(
          children: [
            Text(
              _number.isEmpty ? 'أدخل الرقم' : _number,
              style: TextStyle(
                fontSize: _number.isEmpty ? 20 : 34,
                fontWeight: FontWeight.w800,
                color: _number.isEmpty ? scheme.onSurfaceVariant : scheme.onSurface,
                letterSpacing: 1.5,
              ),
            ),
            if (contact != null) ...[
              const SizedBox(height: 4),
              Text('📞 ${contact.name}', style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700)),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 44),
          child: Column(
            children: [
              for (final row in [_keys.sublist(0, 3), _keys.sublist(3, 6), _keys.sublist(6, 9)])
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: row.map((k) => _dialKey(k.$1, k.$2, scheme)).toList(),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _dialKey('*', '', scheme),
                  _dialKey('0', '+', scheme),
                  _dialKey('#', '', scheme),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 76),
              GestureDetector(
                onTap: _number.isEmpty ? null : _call,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _number.isEmpty ? scheme.onSurface.withValues(alpha: 0.1) : const Color(0xFF00B894),
                    boxShadow: _number.isEmpty
                        ? []
                        : [BoxShadow(color: const Color(0xFF00B894).withValues(alpha: 0.5), blurRadius: 18, offset: const Offset(0, 6))],
                  ),
                  child: const Icon(Icons.call_rounded, color: Colors.white, size: 28),
                ),
              ),
              SizedBox(
                width: 76,
                child: _number.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        onPressed: () => setState(() {
                          _number = _number.substring(0, _number.length - 1);
                        }),
                        icon: const Icon(Icons.backspace_rounded),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dialKey(String digit, String sub, ColorScheme scheme) {
    return GestureDetector(
      onTap: () => setState(() => _number += digit),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.onSurface.withValues(alpha: 0.05)),
              alignment: Alignment.center,
              child: Text(digit, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 2),
            Text(sub, style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  void _call() {
    final contact = widget.state.findContact(_number);
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => InCallScreen(
        state: widget.state,
        name: contact?.name ?? _number,
        number: _number,
      ),
    ));
  }
}

class InCallScreen extends StatefulWidget {
  const InCallScreen({super.key, required this.state, required this.name, required this.number});
  final AppState state;
  final String name;
  final String number;

  @override
  State<InCallScreen> createState() => _InCallScreenState();
}

class _InCallScreenState extends State<InCallScreen> {
  int _seconds = 0;
  bool _connected = false;
  bool _muted = false;
  bool _speaker = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _seconds++;
        if (_seconds == 3) _connected = true;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _status => _connected
      ? 'متصل ${two(_seconds ~/ 60)}:${two(_seconds % 60)}'
      : 'جارٍ الاتصال...';

  @override
  Widget build(BuildContext context) {
    final hue = (widget.name.hashCode.abs()) % 360;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF134E5E), Color(0xFF0B2E36)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 48),
              Avatar(name: widget.name, hue: hue, size: 110),
              const SizedBox(height: 20),
              Text(widget.name, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(widget.number, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 15)),
              const SizedBox(height: 10),
              Text(_status, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 14)),
              const Spacer(),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 44),
                mainAxisSpacing: 18,
                childAspectRatio: 1.7,
                children: [
                  _ctrl(Icons.mic_off_rounded, 'كتم', _muted, () => setState(() => _muted = !_muted)),
                  _ctrl(Icons.dialpad_rounded, 'لوحة', false, () {}),
                  _ctrl(Icons.volume_up_rounded, 'سماعة', _speaker, () => setState(() => _speaker = !_speaker)),
                  _ctrl(Icons.bluetooth_rounded, 'بلوتوث', false, () {}),
                  _ctrl(Icons.pause_rounded, 'تعليق', false, () {}),
                  _ctrl(Icons.fiber_manual_record_rounded, 'تسجيل', false, () {}),
                ],
              ),
              const SizedBox(height: 26),
              GestureDetector(
                onTap: () {
                  widget.state.logCall(widget.name, widget.number);
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFE53935),
                    boxShadow: [BoxShadow(color: const Color(0xFFE53935).withValues(alpha: 0.5), blurRadius: 22, offset: const Offset(0, 8))],
                  ),
                  child: const Icon(Icons.call_end_rounded, color: Colors.white, size: 32),
                ),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ctrl(IconData icon, String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? Colors.white : Colors.white.withValues(alpha: 0.12),
            ),
            child: Icon(icon, color: active ? const Color(0xFF134E5E) : Colors.white, size: 24),
          ),
          const SizedBox(height: 5),
          Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 11)),
        ],
      ),
    );
  }
}

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key, required this.state});
  final AppState state;

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final list = widget.state.contacts
        .where((c) => c.name.contains(_query) || c.phone.contains(_query))
        .toList();
    return ScreenPage(
      title: 'جهات الاتصال',
      actions: [
        IconButton(
          icon: const Icon(Icons.add_circle_rounded),
          onPressed: () => _addContactDialog(context),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'ابحث عن جهة اتصال...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(emoji: '🔍', title: 'لا نتائج', subtitle: 'جرّب البحث باسم آخر')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final c = list[i];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                        leading: Avatar(name: c.name, hue: c.hue),
                        title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        subtitle: Text(c.phone, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                c.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
                                color: c.favorite ? const Color(0xFFF7971E) : scheme.onSurfaceVariant,
                              ),
                              onPressed: () => widget.state.toggleFavorite(c),
                            ),
                            IconButton(
                              icon: Icon(Icons.call_rounded, color: scheme.primary),
                              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => InCallScreen(state: widget.state, name: c.name, number: c.phone),
                              )),
                            ),
                          ],
                        ),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => ContactDetailScreen(state: widget.state, contact: c),
                        )),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _addContactDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('جهة اتصال جديدة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: 'الاسم')),
            const SizedBox(height: 12),
            TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: 'الرقم')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                widget.state.addContact(nameCtrl.text.trim(), phoneCtrl.text.trim());
              }
              Navigator.pop(dialogContext);
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}

class ContactDetailScreen extends StatelessWidget {
  const ContactDetailScreen({super.key, required this.state, required this.contact});
  final AppState state;
  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => ScreenPage(
        title: 'الملف الشخصي',
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Center(child: Avatar(name: contact.name, hue: contact.hue, size: 108)),
              const SizedBox(height: 16),
              Center(
                child: Text(contact.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 4),
              Center(child: Text(contact.phone, style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant))),
              const SizedBox(height: 26),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ActionBubble(
                    icon: Icons.call_rounded,
                    label: 'اتصال',
                    color: const Color(0xFF00B894),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => InCallScreen(state: state, name: contact.name, number: contact.phone),
                    )),
                  ),
                  ActionBubble(
                    icon: Icons.chat_bubble_rounded,
                    label: 'رسالة',
                    color: scheme.primary,
                    onTap: () => openApp(context, MessagesScreen(state: state)),
                  ),
                  ActionBubble(
                    icon: contact.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
                    label: contact.favorite ? 'مفضل' : 'إضافة',
                    color: const Color(0xFFF7971E),
                    onTap: () => state.toggleFavorite(contact),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              GlassCard(
                child: Column(
                  children: [
                    _infoRow(Icons.mail_rounded, 'البريد الإلكتروني', '${contact.name.split(' ').first.toLowerCase()}@mail.com'),
                    Divider(color: scheme.onSurface.withValues(alpha: 0.06)),
                    _infoRow(Icons.location_on_rounded, 'العنوان', 'الرياض، المملكة العربية السعودية'),
                    Divider(color: scheme.onSurface.withValues(alpha: 0.06)),
                    _infoRow(Icons.cake_rounded, 'تاريخ الميلاد', '12 ${kMonths[5]}'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Builder(
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                    const SizedBox(height: 2),
                    Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
