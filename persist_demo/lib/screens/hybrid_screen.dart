// lib/screens/hybrid_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/db_helper.dart';

class HybridScreen extends StatefulWidget {
  const HybridScreen({super.key});

  @override
  State<HybridScreen> createState() => _HybridScreenState();
}

class _HybridScreenState extends State<HybridScreen> {
  String _username = '';
  int _noteCount = 0;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('username') ?? '(no username)';
    final notes = await DBHelper.instance.fetchAllNotes();
    setState(() {
      _username = name;
      _noteCount = notes.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hybrid Storage Demo')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('SharedPreferences username: $_username'),
          const SizedBox(height: 8),
          Text('Number of notes in SQLite: $_noteCount'),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/notes'),
            child: const Text('Open Notes (SQLite)'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/'),
            child: const Text('Back to SharedPrefs'),
          ),
        ]),
      ),
    );
  }
}
