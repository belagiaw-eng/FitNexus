import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class AttendanceDashboardScreen extends StatefulWidget {
  const AttendanceDashboardScreen({super.key});

  @override
  _AttendanceDashboardScreenState createState() => _AttendanceDashboardScreenState();
}

class _AttendanceDashboardScreenState extends State<AttendanceDashboardScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _attendanceList = [];
  List<dynamic> _filteredList = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  // Metrics
  int _totalMembers = 0;
  int _excellentCount = 0;
  int _warningCount = 0;
  double _avgRate = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchAttendanceData();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAttendanceData() async {
    try {
      final data = await _apiService.getAttendanceDashboard();
      setState(() {
        _attendanceList = data;
        _filteredList = data;
        _calculateMetrics(data);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading attendance dashboard: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _calculateMetrics(List<dynamic> list) {
    if (list.isEmpty) {
      _totalMembers = 0;
      _excellentCount = 0;
      _warningCount = 0;
      _avgRate = 0.0;
      return;
    }

    _totalMembers = list.length;
    _excellentCount = list.where((item) => item['attendanceStatus'] == 'Excellent').length;
    _warningCount = list.where((item) => item['attendanceStatus'] == 'Warning').length;

    double totalRate = 0.0;
    for (var item in list) {
      totalRate += (item['attendanceRate'] as num).toDouble();
    }
    _avgRate = totalRate / _totalMembers;
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filteredList = _attendanceList;
      } else {
        _filteredList = _attendanceList.where((item) {
          final name = (item['memberName'] ?? '').toString().toLowerCase();
          final id = (item['memberId'] ?? '').toString();
          return name.contains(query) || id.contains(query);
        }).toList();
      }
    });
  }

  void _showMemberQuickDetails(dynamic item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF131528),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final rate = (item['attendanceRate'] as num).toDouble();
        final status = item['attendanceStatus'] ?? 'Excellent';
        
        Color statusColor = const Color(0xFF00E676);
        if (status == 'Warning') {
          statusColor = Colors.orangeAccent;
        } else if (status == 'Critical') {
          statusColor = Colors.redAccent;
        } else if (status == 'Good') {
          statusColor = Colors.blueAccent;
        }

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF131528),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: const Color(0xFF22244C), width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: const Color(0xFF2A2B4D),
                    backgroundImage: item['photo'] != null && item['photo'].toString().isNotEmpty
                        ? NetworkImage(item['photo'])
                        : null,
                    child: item['photo'] == null || item['photo'].toString().isEmpty
                        ? const Icon(Icons.person, size: 35, color: Colors.white70)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['memberName'] ?? 'Member',
                          style: GoogleFonts.rubik(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        Text(
                          "Member ID: ${item['memberId']}",
                          style: const TextStyle(color: Colors.white38, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 30, color: Color(0xFF22244C)),
              _buildDetailRow('Total Bookings:', '${item['totalBookings']} sessions'),
              _buildDetailRow('Attended:', '${item['attendedSessions']}', valueColor: const Color(0xFF00E676)),
              _buildDetailRow('Absent:', '${item['absentSessions']}', valueColor: Colors.redAccent),
              _buildDetailRow('Attendance Rate:', '${rate.toStringAsFixed(1)}%', valueColor: statusColor),
              _buildDetailRow(
                'Status:',
                status,
                valueColor: statusColor,
                isBold: true,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007bff),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.white70, fontWeight: FontWeight.w500)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isBold || valueColor != null ? FontWeight.bold : FontWeight.w600,
              color: valueColor ?? Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: 'Search...',
        hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
        prefixIcon: const Icon(Icons.search, color: Colors.white38, size: 18),
        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        filled: true,
        fillColor: const Color(0xFF1E203C),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF007bff), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14162D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF22244C)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceRow(dynamic item) {
    final rate = (item['attendanceRate'] as num).toDouble();
    final status = item['attendanceStatus'] ?? 'Excellent';
    
    Color statusColor = const Color(0xFF00E676);
    if (status == 'Warning') {
      statusColor = Colors.orangeAccent;
    } else if (status == 'Critical') {
      statusColor = Colors.redAccent;
    } else if (status == 'Good') {
      statusColor = Colors.blueAccent;
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161830),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF22244C)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFF2A2B4D),
                backgroundImage: item['photo'] != null && item['photo'].toString().isNotEmpty
                    ? NetworkImage(item['photo'])
                    : null,
                child: item['photo'] == null || item['photo'].toString().isEmpty
                    ? const Icon(Icons.person, color: Colors.white70)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['memberName'] ?? 'Member',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Text(
                      'ID: ${item['memberId']}',
                      style: const TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // View Button
              SizedBox(
                height: 32,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007bff),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: () => _showMemberQuickDetails(item),
                  child: const Text('View', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Attend Details Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMiniStat('Total', item['totalBookings'].toString()),
              _buildMiniStat('Attended', item['attendedSessions'].toString(), color: const Color(0xFF00E676)),
              _buildMiniStat('Absent', item['absentSessions'].toString(), color: Colors.redAccent),
              _buildMiniStat('Rate', '${rate.toStringAsFixed(0)}%', color: statusColor),
            ],
          ),
          const SizedBox(height: 12),
          // Linear progress bar for rate
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: rate / 100,
              minHeight: 5,
              backgroundColor: const Color(0xFF22244C),
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, {Color? color}) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color ?? Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1020),
      appBar: AppBar(
        title: Text(
          'Attendance Dashboard',
          style: GoogleFonts.balooThambi2(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24),
        ),
        backgroundColor: const Color(0xFF0F1020),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF007bff)))
          : RefreshIndicator(
              onRefresh: _fetchAttendanceData,
              color: const Color(0xFF007bff),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 750;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header Labels
                        Center(
                          child: Column(
                            children: [
                              const Text(
                                'GYM INSIGHTS',
                                style: TextStyle(
                                  color: Color(0xFF007bff),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Attendance Dashboard',
                                style: GoogleFonts.balooThambi2(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 32,
                                ),
                              ),
                              const Text(
                                'Track member commitment & performance',
                                style: TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),

                        // Metrics row / Grid
                        isWide
                            ? Row(
                                children: [
                                  Expanded(child: _buildMetricCard('Members', _totalMembers.toString(), Icons.people, Colors.blueAccent)),
                                  const SizedBox(width: 12),
                                  Expanded(child: _buildMetricCard('Excellent', _excellentCount.toString(), Icons.star, Colors.greenAccent)),
                                  const SizedBox(width: 12),
                                  Expanded(child: _buildMetricCard('Warning', _warningCount.toString(), Icons.warning, Colors.orangeAccent)),
                                  const SizedBox(width: 12),
                                  Expanded(child: _buildMetricCard('Avg Rate', '${_avgRate.toStringAsFixed(0)}%', Icons.show_chart, Colors.purpleAccent)),
                                ],
                              )
                            : GridView.count(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                shrinkWrap: true,
                                childAspectRatio: 1.4,
                                physics: const NeverScrollableScrollPhysics(),
                                children: [
                                  _buildMetricCard('Members', _totalMembers.toString(), Icons.people, Colors.blueAccent),
                                  _buildMetricCard('Excellent', _excellentCount.toString(), Icons.star, Colors.greenAccent),
                                  _buildMetricCard('Warning', _warningCount.toString(), Icons.warning, Colors.orangeAccent),
                                  _buildMetricCard('Avg Rate', '${_avgRate.toStringAsFixed(0)}%', Icons.show_chart, Colors.purpleAccent),
                                ],
                              ),
                        const SizedBox(height: 35),

                        // Search and title Row
                        isWide
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Members Overview',
                                        style: GoogleFonts.rubik(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const Text(
                                        'Monitor performance & risks',
                                        style: TextStyle(color: Colors.white54, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                  // Search box
                                  SizedBox(
                                    width: 250,
                                    height: 42,
                                    child: _buildSearchField(),
                                  ),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Members Overview',
                                    style: GoogleFonts.rubik(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'Monitor performance & risks',
                                    style: TextStyle(color: Colors.white54, fontSize: 13),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildSearchField(),
                                ],
                              ),
                        const SizedBox(height: 20),

                        // Members List/Table
                        _filteredList.isEmpty
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 60.0),
                                  child: Text(
                                    'No matching members found.',
                                    style: TextStyle(color: Colors.white70, fontSize: 16),
                                  ),
                                ),
                              )
                            : isWide
                                ? Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: const Color(0xFF22244C)),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Column(
                                        children: [
                                          const AttendanceTableHeader(),
                                          ..._filteredList.map((item) => AttendanceTableRowWidget(
                                                item: item,
                                                onViewPressed: () => _showMemberQuickDetails(item),
                                              )),
                                        ],
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: _filteredList.length,
                                    itemBuilder: (context, index) {
                                      final item = _filteredList[index];
                                      return _buildAttendanceRow(item);
                                    },
                                  ),
                      ],
                    );
                  },
                ),
              ),
            ),
    );
  }
}

class AttendanceTableHeader extends StatelessWidget {
  const AttendanceTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF14162D),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: const Row(
        children: [
          Expanded(flex: 3, child: Text('Member', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold))),
          Expanded(flex: 1, child: Text('Total', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold))),
          Expanded(flex: 1, child: Text('Attended', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold))),
          Expanded(flex: 1, child: Text('Absent', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold))),
          Expanded(flex: 2, child: Text('Rate', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold))),
          Expanded(flex: 2, child: Text('Status', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold))),
          Expanded(flex: 2, child: Text('Action', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }
}

class AttendanceTableRowWidget extends StatelessWidget {
  final dynamic item;
  final VoidCallback onViewPressed;

  const AttendanceTableRowWidget({
    super.key,
    required this.item,
    required this.onViewPressed,
  });

  @override
  Widget build(BuildContext context) {
    final rate = (item['attendanceRate'] as num).toDouble();
    final status = item['attendanceStatus'] ?? 'Excellent';
    
    Color statusColor = const Color(0xFF00E676);
    if (status == 'Warning') {
      statusColor = Colors.orangeAccent;
    } else if (status == 'Critical') {
      statusColor = Colors.redAccent;
    } else if (status == 'Good') {
      statusColor = Colors.blueAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF161830),
        border: Border(
          bottom: BorderSide(color: Color(0xFF22244C), width: 1),
        ),
      ),
      child: Row(
        children: [
          // Member info
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF2A2B4D),
                  backgroundImage: item['photo'] != null && item['photo'].toString().isNotEmpty
                      ? NetworkImage(item['photo'])
                      : null,
                  child: item['photo'] == null || item['photo'].toString().isEmpty
                      ? const Icon(Icons.person, color: Colors.white70, size: 20)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['memberName'] ?? 'Member',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'ID: ${item['memberId']}',
                        style: const TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Total
          Expanded(
            flex: 1,
            child: Text(
              item['totalBookings'].toString(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          // Attended
          Expanded(
            flex: 1,
            child: Text(
              item['attendedSessions'].toString(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          // Absent
          Expanded(
            flex: 1,
            child: Text(
              item['absentSessions'].toString(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          // Rate
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${rate.toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: SizedBox(
                    width: 80,
                    height: 4,
                    child: LinearProgressIndicator(
                      value: rate / 100,
                      backgroundColor: const Color(0xFF22244C),
                      valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Status
          Expanded(
            flex: 2,
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          // Action button
          Expanded(
            flex: 2,
            child: Center(
              child: SizedBox(
                height: 32,
                width: 70,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007bff),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: onViewPressed,
                  child: const Text('View', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
