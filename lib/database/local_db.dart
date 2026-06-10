import 'package:hive/hive.dart';

class LocalDb {
  static const String boxName = "biometric_box";

  /* =========================
     INIT HIVE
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
     GET ALL RECORDS
  ========================= */
  static List<Map<String, dynamic>> getAllRecords() {
    return _box.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

/* =========================
   CHECK IF CAPTURED
========================= */
static bool isCaptured(String rollNo) {
  return _box.values.any(
    (e) => e["roll_no"] == rollNo,
  );
}
  /* =========================
     GET UNSYNCED
  ========================= */
  static List<Map<String, dynamic>> getUnsynced() {
    return _box.values
        .where((e) => e["synced"] == false)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  /* =========================
     GET SYNCED
  ========================= */
  static List<Map<String, dynamic>> getSynced() {
    return _box.values
        .where((e) => e["synced"] == true)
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

  /* =========================
     TOTAL RECORDS
  ========================= */
  static int getTotalCount() {
    return _box.length;
  }

  /* =========================
     PENDING SYNC COUNT
  ========================= */
  static int getPendingCount() {
    return _box.values
        .where((e) => e["synced"] == false)
        .length;
  }

  /* =========================
     SYNCED COUNT
  ========================= */
  static int getSyncedCount() {
    return _box.values
        .where((e) => e["synced"] == true)
        .length;
  }

  /* =========================
     CHECK CANDIDATE STATUS
  ========================= */
  static String getCandidateStatus(String rollNo) {

    for (var item in _box.values) {

      if (item["roll_no"] == rollNo) {

        if (item["synced"] == true) {
          return "SYNCED";
        }

        return "PENDING_SYNC";
      }
    }

    return "NOT_CAPTURED";
  }

  /* =========================
     DELETE SYNCED RECORDS
     (OPTIONAL)
  ========================= */
  static Future<void> clearSyncedRecords() async {

    final keys = _box.keys.toList();

    for (var key in keys) {

      final item = _box.get(key);

      if (item["synced"] == true) {
        await _box.delete(key);
      }
    }
  }

  /* =========================
     CLEAR ALL
     (ADMIN ONLY)
  ========================= */
  static Future<void> clearAll() async {
    await _box.clear();
  }
}