import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

class MemberDashboardScreen extends StatefulWidget {
  const MemberDashboardScreen({super.key});

  @override
  State<MemberDashboardScreen> createState() => MemberDashboardState();
}

class MemberDashboardState extends State<MemberDashboardScreen> {
  final _api = ApiService();
  int _selectedIndex = 0;

  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _membership;
  List<dynamic> _sessions = [];
  Map<String, dynamic>? _bodyStats;

  bool _loadingProfile = true;
  bool _loadingMembership = true;
  bool _loadingSessions = true;
  bool _loadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  void _loadAll() {
    _loadProfile();
    _loadMembership();
    _loadSessions();
    _loadBodyStats();
  }

  Future<void> _loadProfile() async {
    try {
      final data = await _api.getMemberDashboardMe();
      if (mounted) setState(() { _profile = data; _loadingProfile = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingProfile = false);
    }
  }

  Future<void> _loadMembership() async {
    try {
      final data = await _api.getMemberDashboardMembership();
      if (mounted) setState(() { _membership = data; _loadingMembership = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingMembership = false);
    }
  }

  Future<void> _loadSessions() async {
    try {
      final data = await _api.getMemberDashboardSessions();
      if (mounted) setState(() { _sessions = data; _loadingSessions = false; });
      
      // Schedule end notifications
      for (var s in data) {
        if (s['endDate'] != null && s['sessionId'] != null) {
          try {
            final endTime = DateTime.parse(s['endDate'].replaceAll(' ', 'T'));
            NotificationService().scheduleSessionEndNotification(
                s['sessionId'],
                s['sessionName'] ?? 'Session',
                endTime);
          } catch (e) {
            // format error, ignore
          }
        }
      }
    } catch (_) {
      if (mounted) setState(() => _loadingSessions = false);
    }
  }

  Future<void> _loadBodyStats() async {
    try {
      final data = await _api.getMemberDashboardBodyStats();
      if (mounted) setState(() { _bodyStats = data; _loadingStats = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingStats = false);
    }
  }

  static const _primaryColor = Color(0xFF070093);
  static const _accentColor  = Color(0xFF4F46E5);
  static const _bgColor      = Color(0xFFF0F4FF);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pages = [_buildHome(), _buildSessions(), _buildMembership(), _buildBodyStats()];

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Member Dashboard', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            Text('Welcome, ${auth.name ?? 'Member'}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active, color: Colors.white),
            tooltip: 'Test Notification',
            onPressed: () {
              NotificationService().showImmediateNotification(
                999,
                'Session Ended (Test)',
                'Your Test session has finished. Don\'t forget to renew your session!',
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Test Notification sent! Check your notification bar.'), backgroundColor: Colors.green)
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 3 ? FloatingActionButton.extended(
        onPressed: _showAddBodyStatModal,
        label: const Text('Record Log'),
        icon: const Icon(Icons.add),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
      ) : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        backgroundColor: Colors.white,
        indicatorColor: _primaryColor.withValues(alpha: 0.12),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.fitness_center_outlined), selectedIcon: Icon(Icons.fitness_center), label: 'Sessions'),
          NavigationDestination(icon: Icon(Icons.card_membership_outlined), selectedIcon: Icon(Icons.card_membership), label: 'Membership'),
          NavigationDestination(icon: Icon(Icons.monitor_weight_outlined), selectedIcon: Icon(Icons.monitor_weight), label: 'Body Stats'),
        ],
      ),
    );
  }

  // ─── HOME ──────────────────────────────────────────────────────────────────
  Widget _buildHome() {
    if (_loadingProfile) return const Center(child: CircularProgressIndicator());

    final p = _profile;
    final attendance = p?['attendanceSummary'];
    final rate = (attendance?['attendanceRate'] ?? 0).toDouble();

    return RefreshIndicator(
      onRefresh: () async => _loadAll(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile card
            _glassCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: _primaryColor.withValues(alpha: 0.15),
                    child: Text(
                      (p?['name'] ?? 'M')[0].toUpperCase(),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _primaryColor),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p?['name'] ?? '—', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _primaryColor)),
                        const SizedBox(height: 4),
                        Text(p?['email'] ?? '', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                        Text(p?['phone'] ?? '', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stats row
            Row(
              children: [
                _statCard('Total\nBookings', '${attendance?['totalBookings'] ?? 0}', Icons.bookmark_added_outlined),
                const SizedBox(width: 12),
                _statCard('Attended', '${attendance?['attendedSessions'] ?? 0}', Icons.check_circle_outline),
                const SizedBox(width: 12),
                _statCard('Absent', '${attendance?['absentSessions'] ?? 0}', Icons.cancel_outlined, color: Colors.orange),
              ],
            ),
            const SizedBox(height: 20),

            // Attendance rate
            _glassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Attendance Rate', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _primaryColor)),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: rate / 100,
                    minHeight: 12,
                    borderRadius: BorderRadius.circular(8),
                    backgroundColor: Colors.grey[200],
                    color: rate >= 70 ? Colors.green : rate >= 50 ? Colors.orange : Colors.red,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${rate.toStringAsFixed(1)}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _statusColor(attendance?['attendanceStatus']).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          attendance?['attendanceStatus'] ?? '—',
                          style: TextStyle(color: _statusColor(attendance?['attendanceStatus']), fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Membership quick info
            if (_membership != null && _membership!['hasMembership'] == true)
              _glassCard(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: _primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.card_membership, color: _primaryColor),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_membership!['planName'] ?? 'Active Plan', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('Expires: ${_membership!['endDate'] ?? '—'}', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                      child: const Text('Active', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─── SESSIONS ──────────────────────────────────────────────────────────────
  Widget _buildSessions() {
    if (_loadingSessions) return const Center(child: CircularProgressIndicator());
    if (_sessions.isEmpty) return _empty('You have no booked sessions yet.');

    return RefreshIndicator(
      onRefresh: _loadSessions,
      child: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _sessions.length,
        separatorBuilder: (ctx, idx) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) {
          final s = _sessions[i];
          final attended = s['isAttended'] == true;
          return _glassCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (attended ? Colors.green : _primaryColor).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(attended ? Icons.check_circle : Icons.fitness_center, color: attended ? Colors.green : _primaryColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s['sessionName'] ?? 'Session', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text(s['startDate'] ?? '', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: (attended ? Colors.green : Colors.orange).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    attended ? 'Attended' : 'Pending',
                    style: TextStyle(color: attended ? Colors.green : Colors.orange, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─── MEMBERSHIP ────────────────────────────────────────────────────────────
  Widget _buildMembership() {
    if (_loadingMembership) return const Center(child: CircularProgressIndicator());

    final m = _membership;
    if (m == null || m['hasMembership'] != true) {
      return _empty('You don\'t have an active membership.\nContact the gym to subscribe.');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_primaryColor, _accentColor], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: _primaryColor.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.card_membership, color: Colors.white, size: 30),
                    SizedBox(width: 10),
                    Text('Membership Card', style: TextStyle(color: Colors.white70, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 20),
                Text(m['planName'] ?? 'Plan', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (m['planPrice'] != null)
                  Text('EGP ${m['planPrice']}', style: const TextStyle(color: Colors.white70, fontSize: 18)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Start Date', style: TextStyle(color: Colors.white60, fontSize: 12)),
                      Text(m['startDate'] ?? '—', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ]),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      const Text('End Date', style: TextStyle(color: Colors.white60, fontSize: 12)),
                      Text(m['endDate'] ?? '—', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ]),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _glassCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, color: Colors.green),
                const SizedBox(width: 8),
                Text('Status: ${m['status'] ?? 'Active'}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── BODY STATS ────────────────────────────────────────────────────────────
  Widget _buildBodyStats() {
    if (_loadingStats) return const Center(child: CircularProgressIndicator());
    if (_bodyStats == null) return _empty('No body stats recorded yet.');

    final history = (_bodyStats!['history'] as List?) ?? [];
    final bmi = (_bodyStats!['bmi'] ?? 0).toDouble();
    final tdee = (_bodyStats!['tdee'] ?? 0).toDouble();
    final maintenance = (_bodyStats!['maintenanceCalories'] ?? 0).toDouble();

    final spots = history.asMap().entries.map((e) {
      final w = (e.value['weightKg'] ?? 0).toDouble();
      return FlSpot(e.key.toDouble(), w);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick stats
          Row(
            children: [
              _statCard('BMI', bmi.toStringAsFixed(1), Icons.favorite_outline),
              const SizedBox(width: 12),
              _statCard('TDEE\n(kcal)', tdee.toStringAsFixed(0), Icons.local_fire_department_outlined),
              const SizedBox(width: 12),
              _statCard('Maintenance\n(kcal)', maintenance.toStringAsFixed(0), Icons.restaurant_outlined),
            ],
          ),
          const SizedBox(height: 20),

          if (spots.length >= 2) ...[
            const Text('Weight History', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: _primaryColor)),
            const SizedBox(height: 12),
            _glassCard(
              child: SizedBox(
                height: 200,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: Colors.grey.withValues(alpha: 0.2), strokeWidth: 1)),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: (v, _) => Text('${v.toInt()}kg', style: const TextStyle(fontSize: 10)))),
                      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: _primaryColor,
                        barWidth: 3,
                        belowBarData: BarAreaData(show: true, color: _primaryColor.withValues(alpha: 0.1)),
                        dotData: FlDotData(show: true),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          const Text('History', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: _primaryColor)),
          const SizedBox(height: 12),
          ...history.map((h) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _glassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(h['calculatedAt']?.toString().substring(0, 10) ?? '', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _infoChip('Weight', '${h['weightKg']} kg'),
                      _infoChip('BMI', '${(h['bmi'] ?? 0).toStringAsFixed(1)}'),
                      _infoChip('TDEE', '${(h['tdee'] ?? 0).toStringAsFixed(0)} kcal'),
                    ],
                  ),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }

  // ─── HELPERS ───────────────────────────────────────────────────────────────
  Widget _glassCard({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
    ),
    child: child,
  );

  Widget _statCard(String label, String value, IconData icon, {Color color = _primaryColor}) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        ],
      ),
    ),
  );

  Widget _infoChip(String label, String value) => Column(
    children: [
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
    ],
  );

  void _showAddBodyStatModal() {
    final weightController = TextEditingController();
    final bodyFatController = TextEditingController();
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 24, left: 24, right: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Record New Body Log', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _primaryColor)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: weightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Weight (kg)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: bodyFatController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Body Fat % (Optional)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: _primaryColor, foregroundColor: Colors.white),
                      onPressed: saving ? null : () async {
                        final weight = double.tryParse(weightController.text);
                        if (weight == null || weight <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid weight')));
                          return;
                        }
                        final bodyFat = double.tryParse(bodyFatController.text);
                        
                        setState(() => saving = true);
                        try {
                          await ApiService().addMemberBodyStat(weight, bodyFat);
                          if (context.mounted) {
                            Navigator.pop(context);
                            _loadBodyStats();
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Body stat recorded!')));
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                          }
                        } finally {
                          if (context.mounted) setState(() => saving = false);
                        }
                      },
                      child: saving ? const CircularProgressIndicator(color: Colors.white) : const Text('Save Record', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }
        );
      }
    );
  }

  Widget _empty(String msg) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
        const SizedBox(height: 16),
        Text(msg, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[500], fontSize: 16)),
      ],
    ),
  );

  Color _statusColor(String? status) {
    switch (status) {
      case 'Excellent': return Colors.green;
      case 'Good': return Colors.blue;
      case 'Warning': return Colors.orange;
      default: return Colors.red;
    }
  }
}
