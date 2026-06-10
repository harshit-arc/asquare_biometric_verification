import '../../database/local_db.dart';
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

  int totalCandidates = 0;
  int pendingCandidates = 0;
  int syncedCandidates = 0;

  Timer? heartbeatTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args =
        ModalRoute.of(context)!.settings.arguments
            as Map<String, dynamic>;

    token = args["token"];
    centerCode = args["center_code"];

    initialize();
  }

  Future<void> initialize() async {
    final prefs =
        await SharedPreferences.getInstance();

    deviceId =
        prefs.getString("device_id") ??
            "DEVICE_001";

    SyncService.startBackgroundSync(token);

    startHeartbeat();

    

    await loadSummary();
  }

  

  Future<void> loadSummary() async {
    try {
      final data =
          await ApiService.getAttendanceSummary(
        token: token,
        centerCode: centerCode,
      );

      

      setState(() {
        summaryData = data;
        loadingSummary = false;
        });

await loadDashboardStats();
    } catch (e) {
      setState(() {
        loadingSummary = false;
      });
    }
  }

  void startHeartbeat() {
    heartbeatTimer?.cancel();

    heartbeatTimer = Timer.periodic(
      const Duration(seconds: 25),
      (timer) async {
        if (deviceId == null) return;

        await ApiService.sendHeartbeat(
          token: token,
          deviceId: deviceId!,
          syncing: syncing,
        );
      },
    );
  }

  Future<void> manualSync() async {
    setState(() => syncing = true);

    await SyncService.autoSync(token);

    await loadSummary();

    setState(() => syncing = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.green,
        content: Text("Sync Completed"),
      ),
    );
  }
  Future<void> loadDashboardStats() async {
  try {
    int total = 0;
    int synced = 0;

    for (var item in summaryData) {
       total += int.tryParse(
        item["total_candidates"].toString(),
      ) ??
      0;

  synced += int.tryParse(
        item["completed"].toString(),
      ) ??
      0;
}

    setState(() {
      totalCandidates = total;
      syncedCandidates = synced;
      pendingCandidates = total - synced;
    });
  } catch (e) {
    debugPrint("Dashboard Stats Error: $e");
  }
}
  void logout() {
    SyncService.stopBackgroundSync();
    heartbeatTimer?.cancel();

    Navigator.pushReplacementNamed(
      context,
      '/',
    );
  }

  @override
  void dispose() {
    heartbeatTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F7FA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        title: const Text(
          "ASQUARE BIOMETRIC",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.sync),
                onPressed:
                    syncing ? null : manualSync,
              ),
              if (syncing)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child:
                      CircularProgressIndicator(
                    strokeWidth: 2,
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
          padding:
              const EdgeInsets.all(16),
          children: [
            Container(
  width: double.infinity,
  padding: const EdgeInsets.all(24),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(24),
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF2563EB),
        Color(0xFF1E40AF),
      ],
    ),
  ),
  child: Column(
    children: [
      const Icon(
        Icons.business,
        size: 60,
        color: Colors.white,
      ),
      const SizedBox(height: 12),
      const Text(
        "CENTER DASHBOARD",
        style: TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        centerCode,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 18,
        ),
      ),
    ],
  ),
),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _statCard(
                    "Total",
                    totalCandidates.toString(),
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard(
                    "Synced",
                    syncedCandidates.toString(),
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard(
                    "Pending",
                    pendingCandidates.toString(),
                    Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              "Shift Summary",
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            if (loadingSummary)
              const Center(
                child:
                    CircularProgressIndicator(),
              )
            else if (summaryData.isEmpty)
              const Center(
                child: Text(
                  "No Data Available",
                ),
              )
            else
              ...summaryData.map(
                (shiftData) {
                  final total = int.tryParse(
                    shiftData["total_candidates"].toString(),
                    ) ??
                     0;
                     final completed = int.tryParse(
                      shiftData["completed"].toString(),
                      ) ??
                      0;
                      final percent =
                      total == 0
                      ? 0.0
                      : completed / total;

                  return Container(
                    margin:
                        const EdgeInsets.only(
                            bottom: 12),
                    padding:
                        const EdgeInsets.all(
                            16),
                    decoration:
                        BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius
                              .circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color:
                              Colors.black12,
                          blurRadius: 6,
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment
                                  .spaceBetween,
                          children: [
                            Text(
                              shiftData[
                                  "shift"],
                              style:
                                  const TextStyle(
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                            Text(
                              "$completed / $total",
                              style:
                                  const TextStyle(
                                color:
                                    Colors.green,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                            height: 10),
                        LinearProgressIndicator(
                          value: percent,
                        ),
                      ],
                    ),
                  );
                },
              ),

            const SizedBox(height: 25),

            _shiftButton(
                "Shift 1", "SHIFT1"),
            _shiftButton(
                "Shift 2", "SHIFT2"),
            _shiftButton(
                "Shift 3", "SHIFT3"),
          ],
        ),
      ),
    );
  }

  Widget _shiftButton(
      String title,
      String shiftCode) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
              vertical: 8),
      child: SizedBox(
        height: 55,
        child: ElevatedButton(
          onPressed: () async {
            await Navigator.pushNamed(
              context,
              "/candidates",
              arguments: {
                "token": token,
                "centerCode":
                    centerCode,
                "shift": shiftCode,
              },
            );

            await loadSummary();
          },
          child: Text(title),
        ),
      ),
    );
  }

  Widget _statCard(
  String title,
  String value,
  Color color,
) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: color.withOpacity(0.3),
      ),
      boxShadow: const [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 6,
        ),
      ],
    ),
    child: Column(
      children: [
        Icon(
          title == "Total"
              ? Icons.people
              : title == "Synced"
                  ? Icons.check_circle
                  : Icons.sync_problem,
          color: color,
          size: 28,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            color: Colors.black54,
          ),
        ),
      ],
    ),
  );
}
}