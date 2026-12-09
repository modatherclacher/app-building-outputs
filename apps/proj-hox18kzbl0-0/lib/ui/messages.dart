import 'package:flutter/material.dart';

import '../state.dart';
import 'phone.dart';
import 'widgets.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ScreenPage(
      title: 'الرسائل',
      body: state.conversations.isEmpty
          ? const EmptyState(emoji: '💬', title: 'لا توجد محادثات', subtitle: 'ابدأ محادثة جديدة مع جهة اتصال')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              itemCount: state.conversations.length,
              itemBuilder: (context, i) {
                final c = state.conversations[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                    leading: Avatar(emoji: c.emoji, hue: c.hue),
                    title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    subtitle: Text(
                      c.last,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: c.unread > 0 ? scheme.onSurface : scheme.onSurfaceVariant,
                        fontWeight: c.unread > 0 ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(c.lastTime, style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
                        if (c.unread > 0) ...[
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(20)),
                            child: Text(
                              '${c.unread}',
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ],
                    ),
                    onTap: () {
                      state.openConversation(c);
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => ChatScreen(state: state, conversation: c),
                      ));
                    },
                  ),
                );
              },
            ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.state, required this.conversation});
  final AppState state;
  final Conversation conversation;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.state.sendMessage(widget.conversation, text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final conv = widget.conversation;
    return ScreenPage(
      title: conv.name,
      subtitle: 'متصل الآن',
      actions: [
        IconButton(
          icon: const Icon(Icons.call_rounded),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => InCallScreen(state: widget.state, name: conv.name, number: '0555 000 000'),
          )),
        ),
      ],
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              itemCount: conv.messages.length,
              itemBuilder: (context, i) {
                final msg = conv.messages[conv.messages.length - 1 - i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: msg.me ? CrossAxisAlignment.start : CrossAxisAlignment.end,
                    children: [
                      Align(
                        alignment: msg.me ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                          decoration: BoxDecoration(
                            color: msg.me ? scheme.primary : scheme.onSurface.withValues(alpha: 0.07),
                            borderRadius: BorderRadiusDirectional.only(
                              bottomStart: msg.me ? const Radius.circular(6) : const Radius.circular(20),
                              bottomEnd: msg.me ? const Radius.circular(20) : const Radius.circular(6),
                              topStart: const Radius.circular(20),
                              topEnd: const Radius.circular(20),
                            ),
                          ),
                          child: Text(
                            msg.text,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.4,
                              color: msg.me ? Colors.white : scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(msg.time, style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant)),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            decoration: BoxDecoration(
              color: scheme.onSurface.withValues(alpha: 0.04),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(top: BorderSide(color: scheme.onSurface.withValues(alpha: 0.06))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText: 'اكتب رسالة...',
                      fillColor: Colors.transparent,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _send,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.primary),
                    child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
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
