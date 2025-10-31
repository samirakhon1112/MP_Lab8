// lib/screens/shared_prefs_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;
  const SharedPrefsScreen({super.key, required this.onThemeChanged});

  @override
  State<SharedPrefsScreen> createState() => _SharedPrefsScreenState();
}

class _SharedPrefsScreenState extends State<SharedPrefsScreen> {
  final TextEditingController _usernameController = TextEditingController();
  String? _savedUsername;

  // Task 2: counter persistence
  int _counter = 0;

  // Task 3: theme toggle
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadAllPreferences();
  }

  Future<void> _loadAllPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedUsername = prefs.getString('username');
      _counter = prefs.getInt('counter') ?? 0;
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    });
    // Tell app about theme on load
    widget.onThemeChanged(_isDarkMode ? ThemeMode.dark : ThemeMode.light);
  }

  // Task 1: save username
  Future<void> _saveUsername() async {
    final prefs = await SharedPreferences.getInstance();
    final text = _usernameController.text.trim();
    await prefs.setString('username', text);
    setState(() {
      _savedUsername = text;
      _usernameController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Username saved')));
  }

  // Task 2: increment counter and persist
  Future<void> _incrementCounter() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _counter++;
    });
    await prefs.setInt('counter', _counter);
  }

  Future<void> _decrementCounter() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _counter--;
    });
    await prefs.setInt('counter', _counter);
  }

  // Task 3: theme toggle and persist
  Future<void> _toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = value;
    });
    await prefs.setBool('isDarkMode', _isDarkMode);
    widget.onThemeChanged(_isDarkMode ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shared Preferences Demo'),
        actions: [
          IconButton(
            tooltip: 'Notes (SQLite)',
            icon: const Icon(Icons.note),
            onPressed: () => Navigator.pushNamed(context, '/notes'),
          ),
          IconButton(
            tooltip: 'File Storage',
            icon: const Icon(Icons.folder),
            onPressed: () => Navigator.pushNamed(context, '/file'),
          ),
          IconButton(
            tooltip: 'Hybrid demo',
            icon: const Icon(Icons.storage),
            onPressed: () => Navigator.pushNamed(context, '/hybrid'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Task 1: Save username', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _usernameController,
            decoration: const InputDecoration(labelText: 'Enter username'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: _saveUsername, child: const Text('Save')),
          const SizedBox(height: 8),
          Text(_savedUsername == null ? 'No username saved' : 'Saved username: $_savedUsername'),
          const Divider(height: 32),

          const Text('Task 2: Counter persistence', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Counter: $_counter', style: Theme.of(context).textTheme.titleMedium),
          Row(children: [
            ElevatedButton(onPressed: _incrementCounter, child: const Text('+')),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: _decrementCounter, child: const Text('-')),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('counter');
              setState(() { _counter = 0; });
            }, child: const Text('Reset')),
          ]),
          const Divider(height: 32),

          const Text('Task 3: Dark mode toggle', style: TextStyle(fontWeight: FontWeight.bold)),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: _isDarkMode,
            onChanged: _toggleTheme,
          ),
        ]),
      ),
    );
  }
}
