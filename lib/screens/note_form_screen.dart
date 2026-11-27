import 'package:flutter/material.dart';
import '../models/note_model.dart';

class NoteFormScreen extends StatefulWidget {
  final NoteModel? note;
  const NoteFormScreen({super.key, this.note});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _descriptionController = TextEditingController(text: widget.note?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now().toIso8601String();
    final note = NoteModel(
      id: widget.note?.id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      createdAt: widget.note?.createdAt ?? now,
      updatedAt: now,
    );
    Navigator.pop(context, note);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Note' : 'Create Note')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                _isEditing ? 'Update your note' : 'Write something down',
                style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text('Your notes are stored locally on this device.'),
              const SizedBox(height: 26),
              const Text('TITLE', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Enter note title', counterText: ''),
                validator: (value) => value == null || value.trim().isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 22),
              const Text('DESCRIPTION', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                minLines: 7,
                maxLines: 12,
                maxLength: 5000,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Write your note here...',
                  alignLabelWithHint: true,
                ),
                validator: (value) => value == null || value.trim().isEmpty ? 'Please enter a description' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: Icon(_isEditing ? Icons.check_rounded : Icons.save_rounded),
                  label: Text(_isEditing ? 'Save Changes' : 'Save Note'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
