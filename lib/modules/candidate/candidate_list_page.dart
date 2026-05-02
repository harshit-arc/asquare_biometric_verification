import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class CandidateListPage extends StatefulWidget {
  final String token;
  final String centerCode;
  final String shift;

  const CandidateListPage({
    super.key,
    required this.token,
    required this.centerCode,
    required this.shift,
  });

  @override
  State<CandidateListPage> createState() =>
      _CandidateListPageState();
}

class _CandidateListPageState
    extends State<CandidateListPage> {

  List<Map<String, dynamic>> candidates = [];
  List<Map<String, dynamic>> filtered = [];
  bool isLoading = true;

  int total = 0;
  int completed = 0;
  bool summaryLoading = true;

  @override
  void initState() {
    super.initState();
    loadCandidates();
    loadSummary();
  }

  Future<void> loadCandidates() async {
    final data = await ApiService.getCandidates(
      token: widget.token,
      centerCode: widget.centerCode,
      shift: widget.shift,
    );

    setState(() {
      candidates = List<Map<String, dynamic>>.from(data);
      filtered = candidates;
      isLoading = false;
    });
  }

  Future<void> loadSummary() async {
    final summary =
        await ApiService.getAttendanceSummary(
      token: widget.token,
      centerCode: widget.centerCode,
    );

    final shiftData = summary.firstWhere(
      (s) => s["shift"] == widget.shift,
      orElse: () => null,
    );

    if (shiftData != null) {
      setState(() {
        total = shiftData["total_candidates"];
        completed = shiftData["completed"];
        summaryLoading = false;
      });
    }
  }

  Widget summaryBox(String title, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(title,
            style:
                const TextStyle(color: Colors.white70)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F2F),
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        title: Text("Shift: ${widget.shift}"),
      ),
      body: Column(
        children: [

          if (!summaryLoading)
            Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius:
                    BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceAround,
                children: [
                  summaryBox("Total", total,
                      Colors.white),
                  summaryBox("Completed", completed,
                      Colors.green),
                  summaryBox(
                      "Pending",
                      total - completed,
                      Colors.red),
                ],
              ),
            ),

          Expanded(
            child: isLoading
                ? const Center(
                    child:
                        CircularProgressIndicator())
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final c =
                          filtered[index];

                      final isDone =
                          c["captured_at"] !=
                              null;

                      return Card(
                        color: Colors.white10,
                        child: ListTile(
                          title: Text(
                            c["name"],
                            style: const TextStyle(
                                color: Colors
                                    .white),
                          ),
                          subtitle: Text(
                            c["roll_no"],
                            style: const TextStyle(
                                color: Colors
                                    .white70),
                          ),
                          trailing: isDone
                              ? const Icon(
                                  Icons
                                      .check_circle,
                                  color:
                                      Colors.green,
                                )
                              : const Icon(
                                  Icons
                                      .arrow_forward_ios,
                                  color: Colors
                                      .white70,
                                ),
                          onTap: () async {
                            await Navigator
                                .pushNamed(
                              context,
                              "/candidate-detail",
                              arguments: {
                                "token":
                                    widget.token,
                                "centerCode":
                                    widget
                                        .centerCode,
                                "shift":
                                    widget.shift,
                                "candidate":
                                    c,
                              },
                            );

                            loadCandidates();
                            loadSummary();
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
