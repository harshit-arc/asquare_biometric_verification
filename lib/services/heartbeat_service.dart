import 'dart:async';
import 'api_service.dart';
import 'device_service.dart';
import '../utils/local_storage.dart';

class HeartbeatService {
  static Timer? _timer;
  static bool _syncing = false;

  static void start() {
    _timer ??= Timer.periodic(
      const Duration(seconds: 10),
      (_) async {
        final centerId = await LocalStorage.getCenterId();
        if (centerId == null) return;

        final deviceId = await DeviceService.getDeviceId();

        await ApiService.sendHeartbeat(
          centerId: centerId,
          deviceId: deviceId,
          syncing: _syncing,
        );
      },
    );
  }

  static void setSyncing(bool value) {
    _syncing = value;
  }

  static void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
