import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store_state.dart';
import '../utils.dart';
import '../widgets/common.dart';

class AdminBotsTab extends StatefulWidget {
  const AdminBotsTab({super.key, required this.state});

  final StoreState state;

  @override
  State<AdminBotsTab> createState() => _AdminBotsTabState();
}

class _AdminBotsTabState extends State<AdminBotsTab>
    with AutomaticKeepAliveClientMixin<AdminBotsTab> {
  final TextEditingController _orderToken = TextEditingController();
  final TextEditingController _orderChat = TextEditingController();
  final TextEditingController _adminToken = TextEditingController();
  final TextEditingController _adminChat = TextEditingController();
  final TextEditingController _command = TextEditingController();
  bool _orderTokenHidden = true;
  bool _adminTokenHidden = true;
  bool _sendingCommand = false;

  static const List<String> _quickCommands = [
    '/stats',
    '/orders',
    '/products',
    '/help',
  ];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final state = widget.state;
    _orderToken.text = state.orderBotToken;
    _orderChat.text = state.orderBotChatId;
    _adminToken.text = state.adminBotToken;
    _adminChat.text = state.adminBotChatId;
  }

  @override
  void dispose() {
    _orderToken.dispose();
    _orderChat.dispose();
    _adminToken.dispose();
    _adminChat.dispose();
    _command.dispose();
    super.dispose();
  }

  Future<void> _connectOrderBot() async {
    FocusScope.of(context).unfocus();
    final ok = await widget.state.connectOrderBot(
      token: _orderToken.text,
      chatId: _orderChat.text,
    );
    if (!mounted) {
      return;
    }
    if (ok) {
      showAppSnack(context, 'تم ربط بوت الطلبات بنجاح');
    }
  }

  Future<void> _connectAdminBot() async {
    FocusScope.of(context).unfocus();
    final ok = await widget.state.connectAdminBot(
      token: _adminToken.text,
      chatId: _adminChat.text,
    );
    if (!mounted) {
      return;
    }
    if (ok) {
      showAppSnack(context, 'تم ربط بوت لوحة التحكم بنجاح');
    }
  }

  void _disconnectOrderBot() {
    widget.state.disconnectBot(BotKind.orders);
    _orderToken.clear();
    _orderChat.clear();
    showAppSnack(context, 'تم فصل بوت الطلبات');
  }

  void _disconnectAdminBot() {
    widget.state.disconnectBot(BotKind.admin);
    _adminToken.clear();
    _adminChat.clear();
    showAppSnack(context, 'تم فصل بوت لوحة التحكم');
  }

  Future<void> _sendCommand([String? raw]) async {
    final text = (raw ?? _command.text).trim();
    if (text.isEmpty || _sendingCommand) {
      return;
    }
    _command.clear();
    setState(() => _sendingCommand = true);
    await widget.state.runAdminCommand(text);
    if (!mounted) {
      return;
    }
    setState(() => _sendingCommand = false);
  }

  List<BotMessage> _latest(BotKind kind, int count) {
    final all = widget.state.messagesFor(kind);
    if (all.length <= count) {
      return all;
    }
    return all.sublist(all.length - count);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = widget.state;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final adminMessages = _latest(BotKind.admin, 5);
    final orderMessages = _latest(BotKind.orders, 4);

    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          'بوتات تيليجرام',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'بوت الطلبات يستقبل إشعارات الطلبات وتحديثات حالتها فقط، وبوت الإدارة ينفذ أوامر التحكم الكاملة. يعمل البوتان في وضع المحاكاة داخل التطبيق، ويمكن ربطهما فعلياً برمز BotFather ومعرّف المحادثة.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 16),
        _BotLinkCard(
          title: 'بوت الطلبات',
          subtitle: 'إشعارات الطلبات فقط',
          icon: Icons.receipt_long_outlined,
          tokenController: _orderToken,
          chatController: _orderChat,
          chatLabel: 'معرّف محادثة الطلبات',
          chatHint: '-1001234567890 أو @my_channel',
          chatHelper:
              'معرّف المجموعة أو القناة التي يستقبل فيها بوت الطلبات الإشعارات.',
          connected: state.orderBotConnected,
          busy: state.orderBotBusy,
          error: state.orderBotError,
          username: state.orderBotUsername,
          chatTitle: state.orderBotChatTitle,
          obscureToken: _orderTokenHidden,
          onToggleObscure: () =>
              setState(() => _orderTokenHidden = !_orderTokenHidden),
          onTokenChanged: (_) => state.clearBotError(BotKind.orders),
          onChatChanged: (_) => state.clearBotError(BotKind.orders),
          onConnect: _connectOrderBot,
          onDisconnect: _disconnectOrderBot,
        ),
        const SizedBox(height: 16),
        _BotLinkCard(
          title: 'بوت لوحة التحكم',
          subtitle: 'أوامر الإدارة الكاملة',
          icon: Icons.admin_panel_settings_outlined,
          tokenController: _adminToken,
          chatController: _adminChat,
          chatLabel: 'معرّف محادثة الإدارة',
          chatHint: '123456789',
          chatHelper:
              'المعرّف الرقمي لمحادثتك الخاصة مع بوت الإدارة. يتم تجاهل الأوامر الواردة من أي محادثة أخرى.',
          connected: state.adminBotConnected,
          busy: state.adminBotBusy,
          error: state.adminBotError,
          username: state.adminBotUsername,
          chatTitle: state.adminBotChatTitle,
          obscureToken: _adminTokenHidden,
          onToggleObscure: () =>
              setState(() => _adminTokenHidden = !_adminTokenHidden),
          onTokenChanged: (_) => state.clearBotError(BotKind.admin),
          onChatChanged: (_) => state.clearBotError(BotKind.admin),
          onConnect: _connectAdminBot,
          onDisconnect: _disconnectAdminBot,
          isAdmin: true,
        ),
        const SizedBox(height: 24),
        Text(
          'محاكي بوت الإدارة',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'جرّب أوامر التحكم كما لو أنك تراسل البوت على تيليجرام. الأوامر هنا تغيّر الطلبات والمنتجات فعلياً في التطبيق.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BotFeed(
                  messages: adminMessages,
                  botLabel: 'بوت الإدارة',
                  emptyText:
                      'لا توجد رسائل بعد. جرّب أحد الأوامر السريعة أو اكتب /help.',
                ),
                if (_sendingCommand)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: const LinearProgressIndicator(minHeight: 4),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  'أوامر سريعة',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final command in _quickCommands)
                      ActionChip(
                        label: Text(command),
                        onPressed: _sendingCommand
                            ? null
                            : () {
                                HapticFeedback.selectionClick();
                                _sendCommand(command);
                              },
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _command,
                        enabled: !_sendingCommand,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (value) {
                          if (!_sendingCommand) {
                            _sendCommand(value);
                          }
                        },
                        decoration: const InputDecoration(
                          hintText: 'اكتب أمراً مثل /complete ORD-1048',
                          prefixIcon: Icon(Icons.terminal_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed:
                          _sendingCommand ? null : () => _sendCommand(),
                      tooltip: 'إرسال الأمر',
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'سجل بوت الطلبات',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'الرسائل التي يرسلها المتجر إلى محادثة الطلبات. لا يستقبل هذا البوت أوامر إدارية.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: _BotFeed(
              messages: orderMessages,
              botLabel: 'بوت الطلبات',
              emptyText:
                  'ستظهر هنا إشعارات الطلبات الجديدة وتحديثات حالتها.',
            ),
          ),
        ),
        const SizedBox(height: 12),
        const InfoPanel(
          icon: Icons.lock_outline_rounded,
          child: Text(
            'تبقى رموز البوتات في ذاكرة التطبيق خلال الجلسة الحالية فقط، ولا تُكتب في ملفات أو قواعد بيانات.',
          ),
        ),
      ],
    );
  }
}

class _BotLinkCard extends StatelessWidget {
  const _BotLinkCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tokenController,
    required this.chatController,
    required this.chatLabel,
    required this.chatHint,
    required this.chatHelper,
    required this.connected,
    required this.busy,
    required this.error,
    required this.username,
    required this.chatTitle,
    required this.obscureToken,
    required this.onToggleObscure,
    required this.onTokenChanged,
    required this.onChatChanged,
    required this.onConnect,
    required this.onDisconnect,
    this.isAdmin = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final TextEditingController tokenController;
  final TextEditingController chatController;
  final String chatLabel;
  final String chatHint;
  final String chatHelper;
  final bool connected;
  final bool busy;
  final String? error;
  final String username;
  final String chatTitle;
  final bool obscureToken;
  final VoidCallback onToggleObscure;
  final ValueChanged<String> onTokenChanged;
  final ValueChanged<String> onChatChanged;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: scheme.onSecondaryContainer),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                _ConnectionBadge(connected: connected, busy: busy),
              ],
            ),
            const SizedBox(height: 12),
            if (connected)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.link_rounded, size: 18, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            username.isEmpty
                                ? 'تم الربط بنجاح'
                                : 'مرتبط بـ @$username',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'المحادثة: $chatTitle',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              Text(
                'وضع المحاكاة: يظهر الإرسال والاستقبال داخل التطبيق فقط. أضف رمز البوت ومعرّف المحادثة لتشغيله على تيليجرام.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            const SizedBox(height: 12),
            TextField(
              controller: tokenController,
              obscureText: obscureToken,
              enabled: !busy,
              textDirection: TextDirection.ltr,
              autocorrect: false,
              enableSuggestions: false,
              onChanged: onTokenChanged,
              decoration: InputDecoration(
                labelText: 'رمز البوت',
                hintText: '123456789:AA...',
                helperText: 'انسخ الرمز من BotFather عبر @BotFather.',
                helperMaxLines: 2,
                prefixIcon: const Icon(Icons.key_outlined),
                suffixIcon: IconButton(
                  onPressed: onToggleObscure,
                  tooltip: obscureToken ? 'إظهار الرمز' : 'إخفاء الرمز',
                  icon: Icon(
                    obscureToken
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: chatController,
              enabled: !busy,
              keyboardType:
                  isAdmin ? TextInputType.number : TextInputType.text,
              textDirection: TextDirection.ltr,
              autocorrect: false,
              onChanged: onChatChanged,
              decoration: InputDecoration(
                labelText: chatLabel,
                hintText: chatHint,
                helperText: chatHelper,
                helperMaxLines: 4,
                prefixIcon: const Icon(Icons.groups_outlined),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              InfoPanel(
                icon: Icons.error_outline_rounded,
                isError: true,
                child: Text(error!),
              ),
            ],
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: busy ? null : onConnect,
                  icon: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2),
                        )
                      : Icon(
                          connected
                              ? Icons.sync_rounded
                              : Icons.link_rounded,
                        ),
                  label: Text(
                    busy
                        ? 'جارٍ التحقق...'
                        : connected
                            ? 'إعادة الربط'
                            : 'ربط البوت',
                  ),
                ),
                if (connected)
                  OutlinedButton.icon(
                    onPressed: busy ? null : onDisconnect,
                    icon: const Icon(Icons.link_off_rounded),
                    label: const Text('فصل البوت'),
                  ),
              ],
            ),
            if (busy) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: const LinearProgressIndicator(minHeight: 5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConnectionBadge extends StatelessWidget {
  const _ConnectionBadge({required this.connected, required this.busy});

  final bool connected;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final completed = statusPalette(context, OrderStatus.completed);
    final Color foreground;
    final Color background;
    final Widget leading;
    final String label;
    if (busy) {
      foreground = scheme.onSecondaryContainer;
      background = scheme.secondaryContainer;
      leading = SizedBox(
        width: 12,
        height: 12,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: foreground,
        ),
      );
      label = 'جارٍ الاتصال';
    } else if (connected) {
      foreground = completed.fg;
      background = completed.bg;
      leading = Icon(Icons.link_rounded, size: 13, color: foreground);
      label = 'متصل';
    } else {
      foreground = scheme.onSurfaceVariant;
      background = scheme.surfaceContainerHighest;
      leading = Icon(
        Icons.auto_awesome_rounded,
        size: 13,
        color: foreground,
      );
      label = 'محاكاة';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: foreground.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BotFeed extends StatelessWidget {
  const _BotFeed({
    required this.messages,
    required this.botLabel,
    required this.emptyText,
  });

  final List<BotMessage> messages;
  final String botLabel;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (messages.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(14),
        child: Text(
          emptyText,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < messages.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == messages.length - 1 ? 0 : 8),
            child: _BotBubble(message: messages[i], botLabel: botLabel),
          ),
      ],
    );
  }
}

class _BotBubble extends StatelessWidget {
  const _BotBubble({required this.message, required this.botLabel});

  final BotMessage message;
  final String botLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    if (message.direction == BotDirection.system) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            message.text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ),
      );
    }
    final incoming = message.direction == BotDirection.incoming;
    final foreground = incoming ? scheme.onPrimaryContainer : scheme.onSurface;
    return Align(
      alignment: incoming
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: incoming
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(incoming ? 16 : 4),
              topEnd: Radius.circular(incoming ? 4 : 16),
              bottomStart: const Radius.circular(16),
              bottomEnd: const Radius.circular(16),
            ),
            border: incoming
                ? null
                : Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.6),
                  ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!incoming) ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.smart_toy_outlined,
                      size: 14,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        botLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
              ],
              Text(
                message.text,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: foreground,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formatTime(message.at),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: foreground.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
