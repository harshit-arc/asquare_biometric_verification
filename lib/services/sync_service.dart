import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../database/local_db.dart';
import '../services/api_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class SyncService {
  static Timer? _timer;

  static void startBackgroundSync(String token) {
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(seconds: 20),
      (_) async => await autoSync(token),
    );
  }

  static void stopBackgroundSync() {
    _timer?.cancel();
  }

  static Future<bool> hasInternet() async {
    final connectivity =
        await Connectivity().checkConnectivity();

    if (connectivity == ConnectivityResult.none) {
      return false;
    }

    try {
      final result =
          await InternetAddress.lookup("google.com");
      return result.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<void> autoSync(String token) async {
    final online = await hasInternet();
    if (!online) return;

    final unsynced = LocalDb.getUnsynced();

    for (var record in unsynced) {
      try {
        final file = File(record["photo_path"]);
        if (!await file.exists()) continue;

        final bytes = await file.readAsBytes();
        final base64Image = base64Encode(bytes);

        await ApiService.saveBiometric(
          token: token,
          rollNo: record["roll_no"],
          shift: record["shift"],
          photoBase64: base64Image,
          deviceId: record["device_id"],
        );

        await LocalDb.markSynced(record["roll_no"]);
      } catch (_) {
        continue;
      }
    }
  }
}
