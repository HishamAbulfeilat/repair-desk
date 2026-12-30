import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'message.dart';
import 'message_page.dart';
import 'new_message_page.dart';
import 'strings.dart';
import 'theme.dart';

/// The first page: all messages, the most urgent first (the backend sorts them).
class ListPage extends StatefulWidget {
  const ListPage({super.key, required this.api, required this.onSwitchLanguage, required this.onServerChanged});

  final Api api;
  final VoidCallback onSwitchLanguage;
  final ValueChanged<String> onServerChanged;

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  List<Message>? _messages; // null until the first answer
  bool _offline = false;
  Status? _filter; // null shows every message
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // Ask again every few seconds, so new messages and AI answers appear by themselves.
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _load());
  }

  @override
  void didUpdateWidget(ListPage oldPage) {
    super.didUpdateWidget(oldPage);
    if (oldPage.api != widget.api) _load();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final api = widget.api;
    try {
      final messages = await api.list();
      if (!mounted || api != widget.api) return;
      setState(() {
        _messages = messages;
        _offline = false;
      });
    } on ApiException {
      // Keep showing the last list we have.
      if (mounted && api == widget.api) setState(() => _offline = true);
    }
  }

  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    _load();
  }

  Future<void> _askServerAddress() async {
    final s = Strings.of(context);
    final field = TextEditingController(text: widget.api.baseUrl);
    final address = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.serverAddress),
        content: TextField(
          controller: field,
          autofocus: true,
          keyboardType: TextInputType.url,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(hintText: 'http://192.168.1.20:3000'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(s.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, field.text.trim()), child: Text(s.save)),
        ],
      ),
    );
    if (address == null || address.isEmpty) return;
    final full = address.startsWith('http') ? address : 'http://$address';
    widget.onServerChanged(full.replaceAll(RegExp(r'/+$'), ''));
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final messages = _messages ?? const <Message>[];
    final shown = [
      for (final message in messages)
        if (_filter == null || message.status == _filter) message,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(s.title, style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (!kIsWeb)
            IconButton(icon: const Icon(Icons.dns_outlined), tooltip: s.serverAddress, onPressed: _askServerAddress),
          TextButton(onPressed: widget.onSwitchLanguage, child: Text(s.otherLanguage)),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(s.newMessage),
        onPressed: () => _open(NewMessagePage(api: widget.api)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_offline) _OfflineBanner(onRetry: _load),
          _StatusFilter(
            messages: messages,
            selected: _filter,
            onSelected: (status) => setState(() => _filter = status),
          ),
          Expanded(
            child: _messages == null && !_offline
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: shown.isEmpty
                        ? ListView(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(48),
                                child: _messages == null && !kIsWeb
                                    ? _ServerNeeded(onPressed: _askServerAddress)
                                    : Text(s.noMessages, textAlign: TextAlign.center),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                            itemCount: shown.length,
                            itemBuilder: (_, index) => MessageCard(
                              message: shown[index],
                              onTap: () => _open(MessagePage(api: widget.api, message: shown[index])),
                            ),
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// What a phone shows on the first start, before it knows where the backend is.
class _ServerNeeded extends StatelessWidget {
  const _ServerNeeded({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Column(
      spacing: 16,
      children: [
        Text(s.serverNeeded, textAlign: TextAlign.center),
        FilledButton(onPressed: onPressed, child: Text(s.serverAddress)),
      ],
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Container(
      color: const Color(0xFFFBE9E7),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(s.offline)),
          TextButton(onPressed: onRetry, child: Text(s.tryAgain)),
        ],
      ),
    );
  }
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.messages, required this.selected, required this.onSelected});

  final List<Message> messages;
  final Status? selected;
  final ValueChanged<Status?> onSelected;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        spacing: 8,
        children: [
          for (final status in [null, ...Status.values])
            ChoiceChip(
              showCheckmark: false,
              label: Text(
                status == null
                    ? '${s.all} ${messages.length}'
                    : '${s.status(status)} ${messages.where((message) => message.status == status).length}',
              ),
              selected: status == selected,
              onSelected: (_) => onSelected(status),
            ),
        ],
      ),
    );
  }
}

class MessageCard extends StatelessWidget {
  const MessageCard({super.key, required this.message, required this.onTap});

  final Message message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final isDone = message.status == Status.done;
    final color = urgencyColor(message.urgency);
    final faded = Theme.of(context).colorScheme.onSurfaceVariant;
    final summary = s.summary(message);

    // The AI's summary when there is one, otherwise the customer's own words.
    final line = summary.isNotEmpty ? summary : message.text;

    return Opacity(
      opacity: isDone ? 0.6 : 1,
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFE1E5DE)),
        ),
        child: InkWell(
          onTap: onTap,
          child: Container(
            // "start" is the left side in English and the right side in Arabic.
            decoration: BoxDecoration(
              border: BorderDirectional(start: BorderSide(color: color, width: 6)),
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(message.customer, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                    Text(formatTime(context, message.receivedAt), style: TextStyle(fontSize: 12, color: faded)),
                  ],
                ),
                Text(
                  line,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textDirection: directionOf(line),
                  style: const TextStyle(fontSize: 15, height: 1.35),
                ),
                Wrap(
                  spacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      s.urgency(message.urgency),
                      style: TextStyle(color: color, fontWeight: FontWeight.w700),
                    ),
                    Text(s.status(message.status), style: TextStyle(color: faded)),
                    if (message.aiStatus == AiStatus.done)
                      Text(s.category(message.category), style: TextStyle(color: faded)),
                    if (message.aiStatus == AiStatus.pending) Text(s.aiReading, style: TextStyle(color: faded)),
                    if (message.aiStatus == AiStatus.failed) Text(s.aiFailedShort, style: TextStyle(color: faded)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String formatTime(BuildContext context, DateTime time) =>
    DateFormat.MMMd(Localizations.localeOf(context).languageCode).add_jm().format(time);
