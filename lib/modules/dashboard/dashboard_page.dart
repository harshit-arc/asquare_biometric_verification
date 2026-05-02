import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/sync_service.dart';
import '../../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {

  late String token;
  late String centerCode;
  String? deviceId;

  bool syncing = false;
  bool loadingSummary = true;
  List<dynamic> summaryData = [];

  Timer? heartbeatTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args =
        ModalRoute.of(context)!.settings.arguments
            as Map<String, dynamic>;

    token = args['token'];
    centerCode = args['center_code'];

    initialize();
  }

  /* ======================
     INITIALIZE
  ====================== */
  Future<void> initialize() async {

    final prefs = await SharedPreferences.getInstance();
    deviceId = prefs.getString("device_id") ?? "DEVICE_001";

    SyncService.startBackgroundSync(token);
    startHeartbeat();

    await loadSummary();
  }

  /* ======================
     LOAD SUMMARY
  ====================== */
  Future<void> loadSummary() async {
    try {
      final data = await ApiService.getAttendanceSummary(
        token: token,
        centerCode: centerCode,
      );

      setState(() {
        summaryData = data;
        loadingSummary = false;
      });

    } catch (_) {
      setState(() => loadingSummary = false);
    }
  }

  /* ======================
     HEARTBEAT TIMER
  ====================== */
  void startHeartbeat() {
    heartbeatTimer?.cancel();

    heartbeatTimer =
        Timer.periodic(const Duration(seconds: 25), (timer) async {
      await ApiService.sendHeartbeat(
        token: token,
        deviceId: deviceId!,
        syncing: syncing,
      );
    });
  }

  /* ======================
     MANUAL SYNC
  ====================== */
  Future<void> manualSync() async {

    setState(() => syncing = true);

    await SyncService.autoSync(token);
    await loadSummary();

    setState(() => syncing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Sync Completed")),
    );
  }

  /* ======================
     LOGOUT
  ====================== */
  void logout() {
    SyncService.stopBackgroundSync();
    heartbeatTimer?.cancel();
    Navigator.pushReplacementNamed(context, '/');
  }

  @override
  void dispose() {
    heartbeatTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F2F),

      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E2A78), Color(0xFF0B0F2F)],
            ),
          ),
        ),
        title: const Text("ASQUARE BIOMETRIC"),
        actions: [

          // 🔵 Sync Button
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.sync),
                onPressed: syncing ? null : manualSync,
              ),
              if (syncing)
                const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
            ],
          ),

          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: loadSummary,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            /* ======================
               CENTER INFO CARD
            ====================== */
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Text(
                    "Center Dashboard",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    centerCode,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            /* ======================
               SHIFT SUMMARY
            ====================== */
            const Text(
              "Shift Summary",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            if (loadingSummary)
              const Center(child: CircularProgressIndicator())
            else if (summaryData.isEmpty)
              const Text(
                "No Data Available",
                style: TextStyle(color: Colors.white70),
              )
            else
              ...summaryData.map((shiftData) {

                final total =
                    shiftData["total_candidates"] ?? 0;
                final completed =
                    shiftData["completed"] ?? 0;

                final percent =
                    total == 0 ? 0 : completed / total;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            shiftData["shift"],
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "$completed / $total",
                            style: const TextStyle(
                                color: Colors.greenAccent),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      LinearProgressIndicator(
                        value: percent,
                        backgroundColor: Colors.white12,
                        color: Colors.greenAccent,
                      ),
                    ],
                  ),
                );
              }).toList(),

            const SizedBox(height: 30),

            /* ======================
               SHIFT BUTTONS
            ====================== */
            _shiftButton("Shift 1"),
            _shiftButton("Shift 2"),
            _shiftButton("Shift 3"),
          ],
        ),
      ),
    );
  }

  Widget _shiftButton(String shift) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
        height: 55,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E2A78),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () async {
            await Navigator.pushNamed(
              context,
              "/candidates",
              arguments: {
                "token": token,
                "centerCode": centerCode,
                "shift": shift,
              },
            );

            // 🔥 Reload summary after coming back
            await loadSummary();
          },
          child: Text(
            shift,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
