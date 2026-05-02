import 'package:hive/hive.dart';


class LocalDb {
  static const String boxName = "biometric_box";

  /* =========================
     INIT HIVE (call in main)
  ========================= */
  static Future<void> init() async {
    await Hive.openBox(boxName);
  }

  static Box get _box => Hive.box(boxName);

  /* =========================
     INSERT BIOMETRIC
  ========================= */
  static Future<void> insertBiometric({
    required String rollNo,
    required String shift,
    required String photoPath,
    required String deviceId,
  }) async {
    await _box.add({
      "roll_no": rollNo,
      "shift": shift,
      "photo_path": photoPath,
      "device_id": deviceId,
      "timestamp": DateTime.now().toIso8601String(),
      "synced": false,
    });
  }

  /* =========================
     GET UNSYNCED RECORDS
  ========================= */
  static List<Map> getUnsynced() {
    return _box.values
        .where((e) => e["synced"] == false)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  /* =========================
     MARK AS SYNCED
  ========================= */
  static Future<void> markSynced(String rollNo) async {
    final keys = _box.keys;

    for (var key in keys) {
      final item = _box.get(key);

      if (item["roll_no"] == rollNo &&
          item["synced"] == false) {
        item["synced"] = true;
        await _box.put(key, item);
      }
    }
  }
}
