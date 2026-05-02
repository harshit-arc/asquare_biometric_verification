import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AttendanceSummaryPage extends StatefulWidget {
  final String token;
  final String centerCode;

  const AttendanceSummaryPage({
    super.key,
    required this.token,
    required this.centerCode,
  });

  @override
  State<AttendanceSummaryPage> createState() =>
      _AttendanceSummaryPageState();
}

class _AttendanceSummaryPageState
    extends State<AttendanceSummaryPage> {

  List<dynamic> summary = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadSummary();
  }

  Future<void> loadSummary() async {
    try {
      final data =
          await ApiService.getAttendanceSummary(
        token: widget.token,
        centerCode: widget.centerCode,
      );

      setState(() {
        summary = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F2F),
      appBar: AppBar(
        title: const Text("Attendance Summary"),
        backgroundColor: Colors.indigo,
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: summary.length,
              itemBuilder: (context, index) {
                final s = summary[index];

                final total = s["total_candidates"] ?? 0;
                final completed = s["completed"] ?? 0;
                final pending = total - completed;

                return Card(
                  color: Colors.white10,
                  margin: const EdgeInsets.all(12),
                  child: ListTile(
                    title: Text(
                      s["shift"] ?? "",
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight:
                              FontWeight.bold),
                    ),
                    subtitle: Text(
                      "Total: $total\nCompleted: $completed\nPending: $pending",
                      style: const TextStyle(
                          color: Colors.white70),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
