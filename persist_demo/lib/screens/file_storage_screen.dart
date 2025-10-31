// lib/screens/file_storage_screen.dart
import 'package:flutter/material.dart';
import '../services/storage_helper.dart';

class FileStorageScreen extends StatefulWidget {
  const FileStorageScreen({super.key});

  @override
  State<FileStorageScreen> createState() => _FileStorageScreenState();
}

class _FileStorageScreenState extends State<FileStorageScreen> {
  final _filename = 'user_data.txt';
  final _controller = TextEditingController();
  final StorageHelper _storage = StorageHelper();
  String _fileContent = '';

  @override
  void initState() {
    super.initState();
    _loadFile();
  }

  Future<void> _loadFile() async {
    final content = await _storage.readString(_filename);
    setState(() { _fileContent = content; });
  }

  Future<void> _writeFile() async {
    final text = _controller.text;
    await _storage.writeString(_filename, text);
    _controller.clear();
    await _loadFile();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved to file')));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('File Storage Demo')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(children: [
          TextField(controller: _controller, decoration: const InputDecoration(labelText: 'Text to save')),
          const SizedBox(height: 8),
          Row(children: [
            ElevatedButton(onPressed: _writeFile, child: const Text('Write')),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: _loadFile, child: const Text('Read')),
          ]),
          const SizedBox(height: 16),
          const Text('File content:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Expanded(child: SingleChildScrollView(child: Text(_fileContent.isEmpty ? '(empty)' : _fileContent))),
        ]),
      ),
    );
  }
}
