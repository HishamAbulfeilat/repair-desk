import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'list_page.dart' show formatTime;
import 'message.dart';
import 'strings.dart';
import 'theme.dart';

/// One message: what the customer wrote, what the AI thinks, and the owner's reply and status.
class MessagePage extends StatefulWidget {
  const MessagePage({super.key, required this.api, required this.message});

  final Api api;
  final Message message;

  @override
  State<MessagePage> createState() => _MessagePageState();
}

class _MessagePageState extends State<MessagePage> {
  late Message _message = widget.message;
  late final _reply = TextEditingController(text: _message.reply);
  late final Timer _timer;
  bool _saving = false;

  bool get _hasUnsavedReply => _reply.text != _message.reply;

  @override
  void initState() {
    super.initState();
    _reply.addListener(() => setState(() {})); // the save button follows the typing
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _waitForAi());
  }

  @override
  void dispose() {
    _timer.cancel();
    _reply.dispose();
    super.dispose();
  }

  /// Shows a newer version of the message, but never replaces text the owner is still typing.
  void _show(Message message) {
    final keepTyping = _hasUnsavedReply;
    setState(() => _message = message);
    if (!keepTyping && _reply.text != message.reply) _reply.text = message.reply;
  }

  Future<void> _waitForAi() async {
    if (_message.aiStatus != AiStatus.pending) return;
    try {
      final message = await widget.api.get(_message.id);
      if (mounted) _show(message);
    } on ApiException {
      // The next round tries again.
    }
  }

  /// Runs one change on the server, then shows the result or says that it was not saved.
  Future<void> _change(Future<Message> Function() change, {String? success}) async {
    final s = Strings.of(context);
    setState(() => _saving = true);
    try {
      final message = await change();
      if (!mounted) return;
      _show(message);
      if (success != null) _say(success);
    } on ApiException {
      if (mounted) _say(s.notSaved);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));

  Future<void> _saveReply() =>
      _change(() => widget.api.update(_message.id, reply: _reply.text), success: Strings.of(context).saved);

  /// A reply that is not saved yet goes along with the new status, so it can't be forgotten.
  void _saveStatus(Status status) {
    final reply = _hasUnsavedReply ? _reply.text : null;
    _change(
      () => widget.api.update(_message.id, status: status, reply: reply),
      success: Strings.of(context).saved,
    );
  }

  void _copyReply() {
    Clipboard.setData(ClipboardData(text: _reply.text));
    _say(Strings.of(context).copied);
  }

  Future<void> _askBeforeLeaving() async {
    final s = Strings.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.leaveTitle),
        content: Text(s.leaveText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(s.leave)),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final summary = s.summary(_message);
    final suggestion = _message.suggestedReply;

    return PopScope(
      canPop: !_hasUnsavedReply,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askBeforeLeaving();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_message.customer, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        // Always visible, within reach of the thumb.
        bottomNavigationBar: Material(
          color: Colors.white,
          child: SafeArea(
            minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Label(s.statusTitle),
                _Choice<Status>(
                  values: Status.values,
                  selected: _message.status,
                  label: s.status,
                  color: Theme.of(context).colorScheme.primary,
                  onSelected: _saving ? null : _saveStatus,
                ),
              ],
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            if (summary.isNotEmpty)
              Text(summary, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.35)),
            if (_message.aiStatus == AiStatus.pending) _AiNote(text: s.aiReading),
            if (_message.aiStatus == AiStatus.failed)
              _AiNote(
                text: s.aiFailed,
                action: TextButton(
                  onPressed: _saving ? null : () => _change(() => widget.api.retryAi(_message.id)),
                  child: Text(s.tryAgain),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _Label(s.customerMessage)),
                Text(formatTime(context, _message.receivedAt), style: const TextStyle(fontSize: 12)),
              ],
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: const Color(0xFFE6EBE4), borderRadius: BorderRadius.circular(14)),
              child: SelectableText(
                _message.text.trim().isEmpty ? s.emptyText : _message.text,
                textDirection: directionOf(_message.text.trim().isEmpty ? s.emptyText : _message.text),
                style: const TextStyle(fontSize: 16, height: 1.45),
              ),
            ),
            const SizedBox(height: 20),
            _Label(s.urgencyTitle),
            _Choice<Urgency>(
              values: Urgency.values,
              selected: _message.urgency,
              label: s.urgency,
              color: urgencyColor(_message.urgency),
              onSelected: _saving ? null : (urgency) => _change(() => widget.api.update(_message.id, urgency: urgency)),
            ),
            const SizedBox(height: 20),
            _Label(s.yourReply),
            TextField(
              controller: _reply,
              minLines: 4,
              maxLines: 12,
              maxLength: 4000,
              textDirection: directionOf(_reply.text.isEmpty ? _message.text : _reply.text),
              style: const TextStyle(fontSize: 16, height: 1.45),
              decoration: InputDecoration(hintText: s.replyHint, counterText: ''),
            ),
            if (suggestion.isNotEmpty && _message.aiStatus == AiStatus.done)
              if (_reply.text == suggestion)
                Padding(padding: const EdgeInsets.only(top: 6), child: Text(s.replyNote))
              else
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(onPressed: () => _reply.text = suggestion, child: Text(s.useSuggestion)),
                ),
            const SizedBox(height: 8),
            Row(
              spacing: 8,
              children: [
                FilledButton(onPressed: _hasUnsavedReply && !_saving ? _saveReply : null, child: Text(s.saveReply)),
                OutlinedButton(onPressed: _reply.text.isEmpty ? null : _copyReply, child: Text(s.copy)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
  );
}

class _AiNote extends StatelessWidget {
  const _AiNote({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 8, 8),
    decoration: BoxDecoration(color: const Color(0xFFFFF3D6), borderRadius: BorderRadius.circular(12)),
    child: Row(
      children: [
        Expanded(child: Text(text)),
        ?action,
      ],
    ),
  );
}

/// A row of buttons where exactly one is chosen. Used for the urgency and for the status.
class _Choice<T extends Object> extends StatelessWidget {
  const _Choice({
    required this.values,
    required this.selected,
    required this.label,
    required this.color,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final Color color;
  final ValueChanged<T>? onSelected;

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(selectedBackgroundColor: color, selectedForegroundColor: Colors.white),
        segments: [for (final value in values) ButtonSegment(value: value, label: Text(label(value)))],
        selected: {selected},
        onSelectionChanged: onSelected == null ? null : (choice) => onSelected(choice.first),
      ),
    );
  }
}
