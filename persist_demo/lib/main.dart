import 'package:flutter/material.dart';
import 'screens/shared_prefs_screen.dart';
import 'screens/notes_list_screen.dart';
import 'screens/file_storage_screen.dart';
import 'screens/hybrid_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PersistDemoApp());
}

class PersistDemoApp extends StatefulWidget {
  const PersistDemoApp({super.key});

  @override
  State<PersistDemoApp> createState() => _PersistDemoAppState();
}

class _PersistDemoAppState extends State<PersistDemoApp> {
  // We'll read theme preference inside SharedPrefsScreen and notify via a simple callback.
  // For simplicity in this assignment, the SharedPrefsScreen will be able to call
  // PersistDemoApp.of(context)?.setThemeMode(...). But to keep things simple and
  // focused on SharedPreferences API, we'll implement a lightweight approach:
  ThemeMode _themeMode = ThemeMode.system;

  void setThemeMode(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Persistence Demo',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _themeMode,
      initialRoute: '/',
      routes: {
        '/': (ctx) => SharedPrefsScreen(onThemeChanged: setThemeMode),
        '/notes': (ctx) => const NotesListScreen(),
        '/file': (ctx) => const FileStorageScreen(),
        '/hybrid': (ctx) => const HybridScreen(),
      },
    );
  }
}
