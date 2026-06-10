import 'dart:async';
import 'api_service.dart';
import 'device_service.dart';

class HeartbeatService {
  static Timer? _timer;
  static bool _syncing = false;

  static void start(String token) {

    _timer?.cancel();

    _timer = Timer.periodic(
      const Duration(seconds: 10),
      (_) async {

        final deviceId =
            await DeviceService.getDeviceId();

        try {

          await ApiService.sendHeartbeat(
            token: token,
            deviceId: deviceId,
            syncing: _syncing,
          );

        } catch (_) {}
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