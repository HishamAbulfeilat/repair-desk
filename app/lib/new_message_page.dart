import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'strings.dart';

/// Adds a message as if a customer wrote it, to try the whole path.
class NewMessagePage extends StatefulWidget {
  const NewMessagePage({super.key, required this.api});

  final Api api;

  @override
  State<NewMessagePage> createState() => _NewMessagePageState();
}

class _NewMessagePageState extends State<NewMessagePage> {
  final _customer = TextEditingController();
  final _text = TextEditingController();
  String? _nameError;
  bool _saving = false;

  @override
  void dispose() {
    _customer.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final s = Strings.of(context);
    setState(() => _nameError = _customer.text.trim().isEmpty ? s.nameNeeded : null);
    if (_nameError != null) return;

    setState(() => _saving = true);
    try {
      await widget.api.add(_customer.text.trim(), _text.text);
      if (mounted) Navigator.pop(context);
    } on ApiException {
      if (!mounted) return;
      setState(() => _saving = false); // the text stays on the page, so nothing is lost
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.notSaved)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.newMessage, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(s.newMessageNote),
          const SizedBox(height: 16),
          TextField(
            controller: _customer,
            maxLength: 100,
            decoration: InputDecoration(labelText: s.customerName, errorText: _nameError, counterText: ''),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _text,
            minLines: 5,
            maxLines: 12,
            maxLength: 4000,
            decoration: InputDecoration(labelText: s.messageText, alignLabelWithHint: true, counterText: ''),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _saving ? null : _save, child: Text(s.add)),
        ],
      ),
    );
  }
}
