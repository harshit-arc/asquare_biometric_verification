import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class OfflineStorageService {
  static const String _key = 'biometric_records';

  // Save biometric record offline
  static Future<void> saveBiometricRecord(
      Map<String, dynamic> record) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];
    list.add(jsonEncode(record));
    await prefs.setStringList(_key, list);
  }

  // Get unsynced records
  static Future<List<Map<String, dynamic>>> getUnsyncedRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];

    return list
        .map((e) => jsonDecode(e) as Map<String, dynamic>)
        .where((r) => r['synced'] == false)
        .toList();
  }

  // Mark records as synced
  static Future<void> markRecordsSynced(
      List<Map<String, dynamic>> syncedRecords) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? [];

    final updated = list.map((e) {
      final record = jsonDecode(e);
      for (var r in syncedRecords) {
        if (record['candidate_id'] == r['candidate_id'] &&
            record['shift'] == r['shift']) {
          record['synced'] = true;
        }
      }
      return jsonEncode(record);
    }).toList();

    await prefs.setStringList(_key, updated);
  }
}
