// lib/services/storage_helper.dart
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class StorageHelper {
  Future<String> _localPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  Future<File> _localFile(String filename) async {
    final path = await _localPath();
    return File(join(path, filename));
  }

  Future<void> writeString(String filename, String content) async {
    final file = await _localFile(filename);
    await file.writeAsString(content);
  }

  Future<String> readString(String filename) async {
    try {
      final file = await _localFile(filename);
      if (!await file.exists()) return '';
      return await file.readAsString();
    } catch (e) {
      return '';
    }
  }
}
