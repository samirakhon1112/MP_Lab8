// lib/screens/notes_list_screen.dart
import 'package:flutter/material.dart';
import '../services/db_helper.dart';
import 'note_edit_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  List<Map<String, dynamic>> _notes = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _refreshNotes();
  }

  Future<void> _refreshNotes() async {
    setState(() { _loading = true; });
    final data = await DBHelper.instance.fetchAllNotes();
    setState(() {
      _notes = data;
      _loading = false;
    });
  }

  Future<void> _addDummy() async {
    final now = DateTime.now().toIso8601String();
    final row = {'title': 'Note at $now', 'content': 'This is a dummy note created at $now'};
    await DBHelper.instance.insertNote(row);
    await _refreshNotes();
  }

  Future<void> _deleteNote(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete note?'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      await DBHelper.instance.deleteNote(id);
      await _refreshNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes (SQLite)'),
        actions: [
          IconButton(onPressed: _addDummy, icon: const Icon(Icons.add)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
              ? const Center(child: Text('No notes. Tap + to add.'))
              : ListView.separated(
                  itemCount: _notes.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (ctx, i) {
                    final note = _notes[i];
                    return ListTile(
                      title: Text(note['title']),
                      subtitle: Text(note['content'], maxLines: 1, overflow: TextOverflow.ellipsis),
                      onTap: () async {
                        // open edit screen and wait for refresh
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => NoteEditScreen(note: note)),
                        );
                        await _refreshNotes();
                      },
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteNote(note['id'] as int),
                      ),
                    );
                  },
                ),
    );
  }
}
