import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class MemberDetailsScreen extends StatefulWidget {
  final int memberId;
  const MemberDetailsScreen({super.key, required this.memberId});

  @override
  _MemberDetailsScreenState createState() => _MemberDetailsScreenState();
}

class _MemberDetailsScreenState extends State<MemberDetailsScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _memberData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchMemberDetails();
  }

  Future<void> _fetchMemberDetails() async {
    try {
      final data = await _apiService.getMember(widget.memberId);
      setState(() {
        _memberData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Member Details'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || _memberData == null
              ? Center(child: Text(_error ?? 'Member not found'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Photo and Basic Info
                      Center(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 60,
                              backgroundColor: Colors.blueAccent.withValues(alpha: 0.1),
                              backgroundImage: _memberData!['photo'] != null && _memberData!['photo'].toString().isNotEmpty
                                  ? NetworkImage(ApiService.getImageUrl(_memberData!['photo'], 'members'))
                                  : null,
                              child: _memberData!['photo'] == null || _memberData!['photo'].toString().isEmpty
                                  ? Image.asset('assets/images/user.png', width: 60, height: 60, color: Colors.blueAccent)
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _memberData!['name'] ?? 'N/A',
                              style: GoogleFonts.rubik(fontSize: 26, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.email, size: 16, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(_memberData!['email'] ?? 'N/A', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.phone, size: 16, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(_memberData!['phone'] ?? 'N/A', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(_memberData!['address'] ?? 'N/A', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () => _showAssignPlanDialog(context),
                                  icon: const Icon(Icons.card_membership),
                                  label: const Text('Assign Plan'),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () => _showBookSessionDialog(context),
                                  icon: const Icon(Icons.event_available),
                                  label: const Text('Book Session'),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent, foregroundColor: Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Current Body Stats
                      Card(
                        elevation: 0,
                        color: Colors.blueAccent.withValues(alpha: 0.05),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.blueAccent.withValues(alpha: 0.2))),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.local_fire_department, color: Colors.deepOrange),
                                  const SizedBox(width: 8),
                                  Text('Current Body Stats', style: GoogleFonts.rubik(fontSize: 18, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildStatColumn('BMI', '${_memberData!['bmi']?.toStringAsFixed(1) ?? 'N/A'}'),
                                  _buildStatColumn('TDEE', '${_memberData!['tdee']?.toStringAsFixed(0) ?? 'N/A'} kcal'),
                                  _buildStatColumn('Maintenance', '${_memberData!['maintenanceCalories']?.toStringAsFixed(0) ?? 'N/A'} kcal'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Progress Chart
                      Text(
                        'Progress Chart',
                        style: GoogleFonts.rubik(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: _buildProgressChart(),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Body Stats History Table
                      Text(
                        'Calorie Calculations History',
                        style: GoogleFonts.rubik(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: _buildHistoryTable(),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
      ],
    );
  }

  Widget _buildHistoryTable() {
    final history = _memberData!['bodyStatsHistory'] as List<dynamic>? ?? [];
    if (history.isEmpty) {
      return const Center(child: Text('No history found.'));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.resolveWith((states) => Colors.grey.shade50),
        columnSpacing: 20,
        columns: const [
          DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Weight', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('BMI', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('TDEE', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Maintenance', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Cutting', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Bulking', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
        rows: history.map((record) {
          final date = DateTime.tryParse(record['calculatedAt'] ?? '');
          final formattedDate = date != null ? DateFormat('MM/dd/yyyy\nhh:mm a').format(date) : 'N/A';
          return DataRow(
            cells: [
              DataCell(Text(formattedDate, style: const TextStyle(fontSize: 12))),
              DataCell(Text(record['weightKg']?.toString() ?? '-')),
              DataCell(Text(record['bmi']?.toStringAsFixed(1) ?? '-')),
              DataCell(Text(record['tdee']?.toStringAsFixed(0) ?? '-')),
              DataCell(Text(record['maintenanceCalories']?.toString() ?? '-')),
              DataCell(Text(record['cuttingCalories']?.toString() ?? '-')),
              DataCell(Text(record['bulkingCalories']?.toString() ?? '-')),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProgressChart() {
    final history = _memberData!['bodyStatsHistory'] as List<dynamic>? ?? [];
    if (history.isEmpty || history.length < 2) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Text('Not enough data to display progress chart.'),
        ),
      );
    }

    // Sort ascending for chart (oldest to newest)
    final sortedHistory = List<dynamic>.from(history)
      ..sort((a, b) {
        final d1 = DateTime.tryParse(a['calculatedAt'] ?? '') ?? DateTime.now();
        final d2 = DateTime.tryParse(b['calculatedAt'] ?? '') ?? DateTime.now();
        return d1.compareTo(d2);
      });

    List<FlSpot> bmiSpots = [];
    List<FlSpot> weightSpots = [];

    for (int i = 0; i < sortedHistory.length; i++) {
      final record = sortedHistory[i];
      bmiSpots.add(FlSpot(i.toDouble(), (record['bmi'] as num?)?.toDouble() ?? 0));
      weightSpots.add(FlSpot(i.toDouble(), (record['weightKg'] as num?)?.toDouble() ?? 0));
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 30, height: 10, color: Colors.lightBlue),
            const SizedBox(width: 8),
            const Text('BMI', style: TextStyle(fontSize: 12)),
            const SizedBox(width: 20),
            Container(width: 30, height: 10, color: Colors.pinkAccent.withValues(alpha: 0.6)),
            const SizedBox(width: 8),
            const Text('Weight (kg)', style: TextStyle(fontSize: 12)),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 250,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(show: true, drawVerticalLine: true, getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.shade300, strokeWidth: 1)),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                  ),
                ),
              ),
              borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.shade300)),
              lineBarsData: [
                LineChartBarData(
                  spots: bmiSpots,
                  isCurved: false,
                  color: Colors.lightBlue,
                  barWidth: 2,
                  dotData: FlDotData(show: true),
                ),
                LineChartBarData(
                  spots: weightSpots,
                  isCurved: false,
                  color: Colors.pinkAccent.withValues(alpha: 0.6),
                  barWidth: 2,
                  dotData: FlDotData(show: true),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAssignPlanDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return FutureBuilder<List<dynamic>>(
          future: _apiService.getPlans(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const AlertDialog(content: SizedBox(height: 100, child: Center(child: CircularProgressIndicator())));
            }
            if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
              return AlertDialog(
                title: const Text('Assign Plan'),
                content: const Text('No plans available.'),
                actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
              );
            }
            final plans = snapshot.data!;
            int? selectedPlanId;
            return StatefulBuilder(
              builder: (context, setStateDialog) {
                return AlertDialog(
                  title: const Text('Assign Plan'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<int>(
                        decoration: const InputDecoration(labelText: 'Select Plan', border: OutlineInputBorder()),
                        items: plans.map<DropdownMenuItem<int>>((p) => DropdownMenuItem<int>(value: p['id'], child: Text(p['name']))).toList(),
                        onChanged: (val) => setStateDialog(() => selectedPlanId = val),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    ElevatedButton(
                      onPressed: () async {
                        if (selectedPlanId == null) return;
                        Navigator.pop(ctx);
                        setState(() => _isLoading = true);
                        try {
                          await _apiService.assignMembership(widget.memberId, selectedPlanId!);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Plan assigned successfully!'), backgroundColor: Colors.green));
                          }
                          _fetchMemberDetails();
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
                          }
                          setState(() => _isLoading = false);
                        }
                      },
                      child: const Text('Assign'),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _showBookSessionDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return FutureBuilder<List<dynamic>>(
          future: _apiService.getSessions(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const AlertDialog(content: SizedBox(height: 100, child: Center(child: CircularProgressIndicator())));
            }
            if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
              return AlertDialog(
                title: const Text('Book Session'),
                content: const Text('No sessions available.'),
                actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
              );
            }
            final sessions = snapshot.data!;
            int? selectedSessionId;
            return StatefulBuilder(
              builder: (context, setStateDialog) {
                return AlertDialog(
                  title: const Text('Book Session'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<int>(
                        decoration: const InputDecoration(labelText: 'Select Session', border: OutlineInputBorder()),
                        isExpanded: true,
                        items: sessions.map<DropdownMenuItem<int>>((s) {
                          final name = s['categoryName'] ?? 'Session';
                          final date = s['dateDisplay'] ?? s['startDate'] ?? '';
                          return DropdownMenuItem<int>(value: s['id'], child: Text("$name - $date"));
                        }).toList(),
                        onChanged: (val) => setStateDialog(() => selectedSessionId = val),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    ElevatedButton(
                      onPressed: () async {
                        if (selectedSessionId == null) return;
                        Navigator.pop(ctx);
                        setState(() => _isLoading = true);
                        try {
                          await _apiService.bookSession(selectedSessionId!, widget.memberId);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Session booked successfully!'), backgroundColor: Colors.green));
                          }
                          _fetchMemberDetails();
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
                          }
                          setState(() => _isLoading = false);
                        }
                      },
                      child: const Text('Book'),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}
