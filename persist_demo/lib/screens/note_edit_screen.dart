// lib/screens/note_edit_screen.dart
import 'package:flutter/material.dart';
import '../services/db_helper.dart';

class NoteEditScreen extends StatefulWidget {
  final Map<String, dynamic>? note; // if null -> create new
  const NoteEditScreen({super.key, this.note});

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleCtrl.text = widget.note!['title'] ?? '';
      _contentCtrl.text = widget.note!['content'] ?? '';
    }
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill both fields')));
      return;
    }
    setState(() { _loading = true; });
    if (widget.note == null) {
      await DBHelper.instance.insertNote({'title': title, 'content': content});
    } else {
      await DBHelper.instance.updateNote(widget.note!['id'] as int, {'title': title, 'content': content});
    }
    setState(() { _loading = false; });
    Navigator.of(context).pop(); // return to list (list will refresh)
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.note != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Note' : 'Create Note')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(children: [
          TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 8),
          TextField(controller: _contentCtrl, decoration: const InputDecoration(labelText: 'Content'), maxLines: 6),
          const SizedBox(height: 12),
          _loading ? const CircularProgressIndicator() : ElevatedButton(onPressed: _save, child: const Text('Save')),
        ]),
      ),
    );
  }
}
