import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class ApiService {
  static const String baseUrl = "http://192.168.0.100";
  static const _uuid = Uuid();

  /* ======================
     GENERATE DEVICE ID
  ====================== */
  static String generateDeviceId() {
    return _uuid.v4();
  }

  /* ======================
     CENTER LOGIN
  ====================== */
  static Future<Map<String, dynamic>> login({
    required String centerCode,
    required String password,
  }) async {

    print("LOGIN URL: $baseUrl/api/auth/center/login");

    final response = await http.post(
      Uri.parse("$baseUrl/api/auth/center/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "center_code": centerCode,
        "password": password,
      }),
    );

    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    if (response.statusCode != 200) {
      throw Exception("Invalid center login");
    }

    return jsonDecode(response.body);
  }

  /* ======================
     GET CANDIDATES
  ====================== */
  static Future<List<dynamic>> getCandidates({
    required String token,
    required String centerCode,
    required String shift,
  }) async {

    final response = await http.get(
      Uri.parse(
        "$baseUrl/api/biometric/candidates/$centerCode?shift=$shift",
      ),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load candidates");
    }

    return jsonDecode(response.body)["data"];
  }

  /* ======================
     SAVE BIOMETRIC
  ====================== */
  static Future<void> saveBiometric({
    required String token,
    required String rollNo,
    required String shift,
    required String photoBase64,
    required String deviceId,
  }) async {

    final response = await http.post(
      Uri.parse("$baseUrl/api/biometric/save"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "roll_no": rollNo,
        "shift": shift,
        "photo_base64": photoBase64,
        "device_id": deviceId,
      }),
    );

    print("SAVE STATUS: ${response.statusCode}");
    print("SAVE BODY: ${response.body}");

    if (response.statusCode == 409) {
      throw Exception("Already captured");
    }

    if (response.statusCode != 200) {
      throw Exception("Biometric save failed");
    }
  }

  /* ======================
     HEARTBEAT
  ====================== */
  static Future<void> sendHeartbeat({
    required String token,
    required String deviceId,
    required bool syncing,
  }) async {

    await http.post(
      Uri.parse("$baseUrl/api/biometric/heartbeat"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "device_id": deviceId,
        "syncing": syncing,
      }),
    );
  }

  /* ======================
     ATTENDANCE SUMMARY
  ====================== */
  static Future<List<dynamic>> getAttendanceSummary({
  required String token,
  required String centerCode,
}) async {

  print(
    "SUMMARY URL: $baseUrl/api/admin/center/$centerCode/shift-attendance",
  );

  final response = await http.get(
    Uri.parse(
      "$baseUrl/api/biometric/shift-attendance",
    ),
    headers: {
      "Authorization": "Bearer $token",
    },
  );

  print("SUMMARY STATUS: ${response.statusCode}");
  print("SUMMARY BODY: ${response.body}");

  if (response.statusCode != 200) {
    throw Exception("Failed to fetch attendance");
  }

  return jsonDecode(response.body)["data"];
}
}