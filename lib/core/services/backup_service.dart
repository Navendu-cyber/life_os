import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../database/hive_service.dart';

class BackupService {
  BackupService._();

  /// Exports all Hive box contents into a JSON backup file and opens sharing sheet.
  static Future<void> exportBackup() async {
    final Map<String, dynamic> backupData = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': _boxToMap(HiveService.settingsBox),
      'tasks': _boxToMap(HiveService.tasksBox),
      'streaks': _boxToMap(HiveService.streaksBox),
      'expenses': _boxToMap(HiveService.expensesBox),
    };

    final jsonStr = jsonEncode(backupData);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/lifeos_backup_${DateTime.now().millisecondsSinceEpoch}.json');
    await file.writeAsString(jsonStr);

    final xFile = XFile(file.path);
    await Share.shareXFiles([xFile], text: 'LifeOS App Data Backup');
  }

  /// Lets user pick a backup JSON file and restores it into Hive boxes.
  /// Returns true if backup was successfully imported, false if user cancelled.
  static Future<bool> importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result == null || result.files.single.path == null) {
      return false;
    }

    final file = File(result.files.single.path!);
    final jsonStr = await file.readAsString();
    final Map<String, dynamic> backupData = jsonDecode(jsonStr);

    if (!backupData.containsKey('version') || !backupData.containsKey('settings')) {
      throw Exception('Invalid backup file format');
    }

    // Clear existing boxes
    await HiveService.clearAll();

    // Restore data
    await _mapToBox(HiveService.settingsBox, backupData['settings']);
    await _mapToBox(HiveService.tasksBox, backupData['tasks']);
    await _mapToBox(HiveService.streaksBox, backupData['streaks']);
    await _mapToBox(HiveService.expensesBox, backupData['expenses']);

    return true;
  }

  static Map<String, dynamic> _boxToMap(dynamic box) {
    final Map<String, dynamic> map = {};
    for (final key in box.keys) {
      map[key.toString()] = box.get(key);
    }
    return map;
  }

  static Future<void> _mapToBox(dynamic box, dynamic map) async {
    if (map is Map) {
      for (final entry in map.entries) {
        dynamic key = entry.key;
        final intKey = int.tryParse(entry.key);
        if (intKey != null) {
          key = intKey;
        }
        await box.put(key, entry.value);
      }
    }
  }
}
