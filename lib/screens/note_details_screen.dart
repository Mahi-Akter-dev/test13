import 'package:flutter/material.dart';
import '../db/note_database.dart';
import '../models/note_model.dart';
import 'note_form_screen.dart';

class NoteDetailsScreen extends StatefulWidget {
  final NoteModel note;
  const NoteDetailsScreen({super.key, required this.note});

  @override
  State<NoteDetailsScreen> createState() => _NoteDetailsScreenState();
}

class _NoteDetailsScreenState extends State<NoteDetailsScreen> {
  late NoteModel _note;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _note = widget.note;
  }

  Future<void> _edit() async {
    final updated = await Navigator.push<NoteModel>(
      context,
      MaterialPageRoute(builder: (_) => NoteFormScreen(note: _note)),
    );
    if (updated == null || !mounted) return;
    setState(() => _loading = true);
    try {
      await NoteDatabase.instance.updateNote(updated);
      if (!mounted) return;
      setState(() {
        _note = updated;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      _message('Could not update note');
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('This note will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await NoteDatabase.instance.deleteNote(_note.id!);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) _message('Could not delete note');
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  String _date(String value) {
    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return '';
    const months = ['January','February','March','April','May','June','July','August','September','October','November','December'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Note Details'),
        actions: [
          IconButton(onPressed: _loading ? null : _edit, icon: const Icon(Icons.edit_outlined)),
          IconButton(onPressed: _loading ? null : _delete, icon: const Icon(Icons.delete_outline_rounded)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.sticky_note_2_outlined, size: 42, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 24),
                  Text(_note.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Text('Last updated ${_date(_note.updatedAt)}', style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 18),
                  const Text('DESCRIPTION', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1)),
                  const SizedBox(height: 14),
                  SelectableText(_note.description, style: const TextStyle(fontSize: 16, height: 1.7)),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _edit,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit Note'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
