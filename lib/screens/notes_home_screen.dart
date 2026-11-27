import 'package:flutter/material.dart';
import '../db/note_database.dart';
import '../models/note_model.dart';
import '../widgets/note_card.dart';
import 'note_details_screen.dart';
import 'note_form_screen.dart';

class NotesHomeScreen extends StatefulWidget {
  const NotesHomeScreen({super.key});

  @override
  State<NotesHomeScreen> createState() => _NotesHomeScreenState();
}

class _NotesHomeScreenState extends State<NotesHomeScreen> {
  final _searchController = TextEditingController();
  List<NoteModel> _notes = [];
  bool _loading = true;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final notes = _query.trim().isEmpty
          ? await NoteDatabase.instance.getAllNotes()
          : await NoteDatabase.instance.searchNotesByTitle(_query.trim());
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load notes. Please try again.';
      });
    }
  }

  Future<void> _search(String value) async {
    _query = value;
    await _loadNotes();
  }

  Future<void> _addNote() async {
    final note = await Navigator.push<NoteModel>(
      context,
      MaterialPageRoute(builder: (_) => const NoteFormScreen()),
    );
    if (note == null || !mounted) return;
    try {
      await NoteDatabase.instance.insertNote(note);
      await _loadNotes();
      if (mounted) _message('Note saved successfully');
    } catch (_) {
      if (mounted) _message('Could not save note');
    }
  }

  Future<void> _openDetails(NoteModel note) async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => NoteDetailsScreen(note: note)),
    );
    if (!mounted) return;
    await _loadNotes();
    if (deleted == true && mounted) _message('Note deleted');
  }

  Future<void> _deleteNote(NoteModel note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note?'),
        content: Text('Delete "${note.title}"?'),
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
    if (confirmed != true) return;
    try {
      await NoteDatabase.instance.deleteNote(note.id!);
      await _loadNotes();
      if (mounted) _message('Note deleted');
    } catch (_) {
      if (mounted) _message('Could not delete note');
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_notes.length} ${_notes.length == 1 ? 'note' : 'notes'}',
                style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Capture your thoughts, one note at a time.', style: TextStyle(color: Color(0xFF77778A))),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _searchController,
                    onChanged: _search,
                    decoration: InputDecoration(
                      hintText: 'Search notes by title...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                _search('');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: _content()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNote,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Note'),
      ),
    );
  }

  Widget _content() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            FilledButton(onPressed: _loadNotes, child: const Text('Try again')),
          ],
        ),
      );
    }
    if (_notes.isEmpty) {
      final searching = _query.trim().isNotEmpty;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(searching ? Icons.search_off_rounded : Icons.note_add_outlined, size: 62, color: Colors.blueGrey.shade200),
              const SizedBox(height: 14),
              Text(searching ? 'No matching notes' : 'Your notes start here', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(searching ? 'Try another title.' : 'Tap New Note to create your first note.', textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      itemCount: _notes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final note = _notes[index];
        return NoteCard(
          note: note,
          onTap: () => _openDetails(note),
          onDelete: () => _deleteNote(note),
        );
      },
    );
  }
}
