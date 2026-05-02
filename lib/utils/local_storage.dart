import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  // ---------- LOGIN ----------
  static Future<void> saveLoginData(
      String token, String centerId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('center_id', centerId);
  }

  static Future<String?> getCenterId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('center_id');
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // ---------- SHIFT-WISE REGISTRATION ----------

  static Future<void> markCandidateCompleted(
      String shift, String candidateId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'completed_$shift';

    final list = prefs.getStringList(key) ?? [];

    if (!list.contains(candidateId)) {
      list.add(candidateId);
      await prefs.setStringList(key, list);
    }
  }

  static Future<List<String>> getCompletedCandidates(
      String shift) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('completed_$shift') ?? [];
  }
}
