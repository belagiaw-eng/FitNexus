import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class TrainerDashboardScreen extends StatefulWidget {
  const TrainerDashboardScreen({super.key});

  @override
  State<TrainerDashboardScreen> createState() => _TrainerDashboardScreenState();
}

class _TrainerDashboardScreenState extends State<TrainerDashboardScreen> {
  final _api = ApiService();
  List<dynamic> _sessions = [];
  bool _loadingSessions = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => _loadingSessions = true);
    try {
      final data = await _api.getTrainerDashboardSessions();
      if (mounted) setState(() { _sessions = data; _loadingSessions = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingSessions = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9), // Softer background
      appBar: AppBar(
        backgroundColor: const Color(0xFF0b1a5e),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Trainer Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await auth.logout();
              if (mounted) Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: _loadingSessions
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0b1a5e)))
          : RefreshIndicator(
              onRefresh: _loadSessions,
              color: const Color(0xFF0b1a5e),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Welcome Trainer 👋', style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          const Text('My Sessions', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                          const SizedBox(height: 20),
                          if (_sessions.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(40.0),
                                child: Text("No sessions available yet.", style: TextStyle(fontSize: 16, color: Colors.grey)),
                              ),
                            )
                        ],
                      ),
                    ),
                  ),
                  if (_sessions.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final s = _sessions[index];
                            return _buildSessionCard(s);
                          },
                          childCount: _sessions.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 30)),
                ],
              ),
            ),
    );
  }

  Widget _buildSessionCard(dynamic s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Title and Capacity Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    (s['name'] ?? '').toString().toUpperCase(),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0b1a5e), letterSpacing: 0.5),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.people_alt, size: 14, color: Color(0xFF4F46E5)),
                      const SizedBox(width: 6),
                      Text(
                        'Cap: ${s['capacity']}',
                        style: const TextStyle(color: Color(0xFF4F46E5), fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 16),
            // Details: Dates
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.play_circle_fill, size: 16, color: Color(0xFF64748B)),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Start Date', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    Text(s['startDate']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.stop_circle, size: 16, color: Color(0xFF64748B)),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('End Date', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    Text(s['endDate']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Action Button
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SessionMembersScreen(
                        sessionId: s['id'],
                        sessionName: s['name'],
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.group_add),
                label: const Text('View Members / Attendance', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0b1a5e),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SessionMembersScreen extends StatefulWidget {
  final int sessionId;
  final String sessionName;

  const SessionMembersScreen({super.key, required this.sessionId, required this.sessionName});

  @override
  State<SessionMembersScreen> createState() => _SessionMembersScreenState();
}

class _SessionMembersScreenState extends State<SessionMembersScreen> {
  final _api = ApiService();
  List<dynamic> _members = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    setState(() => _loading = true);
    try {
      final data = await _api.getTrainerSessionMembers(widget.sessionId);
      if (mounted) setState(() { _members = data; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _checkIn(int memberId) async {
    try {
      await _api.checkIn(widget.sessionId, memberId);
      await _loadMembers();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to Check In'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _checkOut(int memberId) async {
    try {
      await _api.checkOut(widget.sessionId, memberId);
      await _loadMembers();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to Check Out'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _showHealthDetails(int memberId, String memberName) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.white)),
    );

    try {
      final healthData = await _api.getMemberHealth(memberId);
      if (!mounted) return;
      Navigator.pop(context); // Close loading

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.favorite, color: Colors.redAccent, size: 28),
              const SizedBox(width: 10),
              Expanded(child: Text('Health: $memberName', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHealthRow('Blood Type', healthData['bloodType'] ?? 'N/A', Icons.water_drop, Colors.red),
              const Divider(),
              _buildHealthRow('Height', healthData['height'] != null ? '${healthData['height']} cm' : 'N/A', Icons.height, Colors.blue),
              const Divider(),
              _buildHealthRow('Weight', healthData['weight'] != null ? '${healthData['weight']} kg' : 'N/A', Icons.monitor_weight, Colors.orange),
              const Divider(),
              _buildHealthRow('Body Fat', healthData['bodyFatPercentage'] != null ? '${healthData['bodyFatPercentage']}%' : 'N/A', Icons.percent, Colors.purple),
              const Divider(),
              _buildHealthRow('Conditions', healthData['medicalConditions'] ?? 'None', Icons.medical_information, Colors.teal),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _showCalculateCaloriesDialog(memberId, memberName, healthData);
              },
              child: const Text('Calculate Calories', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey)),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Close loading
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to load health details'), backgroundColor: Colors.red));
    }
  }

  Future<void> _showCalculateCaloriesDialog(int memberId, String memberName, Map<String, dynamic> healthData) async {
    final ageCtrl = TextEditingController(text: '25');
    final weightCtrl = TextEditingController(text: healthData['weight']?.toString() ?? '');
    final heightCtrl = TextEditingController(text: healthData['height']?.toString() ?? '');
    final bodyFatCtrl = TextEditingController(text: healthData['bodyFatPercentage']?.toString() ?? '');
    String gender = 'Male';
    int activityLevel = 1; // 1 = LightlyActive

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text('Calculate Calories: $memberName', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: ageCtrl, decoration: const InputDecoration(labelText: 'Age'), keyboardType: TextInputType.number),
                    DropdownButtonFormField<String>(
                      initialValue: gender,
                      decoration: const InputDecoration(labelText: 'Gender'),
                      items: const [
                        DropdownMenuItem(value: 'Male', child: Text('Male')),
                        DropdownMenuItem(value: 'Female', child: Text('Female')),
                      ],
                      onChanged: (v) => setDialogState(() => gender = v!),
                    ),
                    TextField(controller: heightCtrl, decoration: const InputDecoration(labelText: 'Height (cm)'), keyboardType: TextInputType.number),
                    TextField(controller: weightCtrl, decoration: const InputDecoration(labelText: 'Weight (kg)'), keyboardType: TextInputType.number),
                    TextField(controller: bodyFatCtrl, decoration: const InputDecoration(labelText: 'Body Fat % (Optional)'), keyboardType: TextInputType.number),
                    DropdownButtonFormField<int>(
                      initialValue: activityLevel,
                      decoration: const InputDecoration(labelText: 'Activity Level'),
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Sedentary')),
                        DropdownMenuItem(value: 1, child: Text('Lightly Active')),
                        DropdownMenuItem(value: 2, child: Text('Moderately Active')),
                        DropdownMenuItem(value: 3, child: Text('Very Active')),
                        DropdownMenuItem(value: 4, child: Text('Super Active')),
                      ],
                      onChanged: (v) => setDialogState(() => activityLevel = v!),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context), 
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey))
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context); // Close dialog
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Calculating...')));
                    try {
                      await _api.saveCalorieCalculation({
                        'memberId': memberId,
                        'age': int.tryParse(ageCtrl.text) ?? 25,
                        'gender': gender,
                        'heightCm': double.tryParse(heightCtrl.text) ?? 0,
                        'weightKg': double.tryParse(weightCtrl.text) ?? 0,
                        'bodyFatPercentage': double.tryParse(bodyFatCtrl.text),
                        'activityLevel': activityLevel
                      });
                      if (mounted) {
                         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Calculation Saved!'), backgroundColor: Colors.green));
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to calculate'), backgroundColor: Colors.red));
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0b1a5e), foregroundColor: Colors.white),
                  child: const Text('Calculate & Save'),
                ),
              ],
            );
          }
        );
      }
    );
  }

  Widget _buildHealthRow(String label, String value, IconData icon, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0b1a5e),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(widget.sessionName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0b1a5e)))
          : RefreshIndicator(
              onRefresh: _loadMembers,
              color: const Color(0xFF0b1a5e),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Session Members', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                          const SizedBox(height: 10),
                          if (_members.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(40.0),
                                child: Text("No members booked in this session.", style: TextStyle(fontSize: 16, color: Colors.grey)),
                              ),
                            )
                        ],
                      ),
                    ),
                  ),
                  if (_members.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return _buildMemberCard(_members[index]);
                          },
                          childCount: _members.length,
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 30)),
                ],
              ),
            ),
    );
  }

  Widget _buildMemberCard(dynamic m) {
    final bool isAttended = m['isAttended'] == true;
    final String checkInTime = m['checkInTime'] ?? 'N/A';
    final String checkOutTime = m['checkOutTime'] ?? 'N/A';
    final memberName = m['memberName'] ?? 'ID: ${m['memberId']}';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Name and Health Button
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF0b1a5e).withValues(alpha: 0.1),
                  child: const Icon(Icons.person, color: Color(0xFF0b1a5e)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    memberName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.redAccent),
                  tooltip: 'View Health Status',
                  onPressed: () => _showHealthDetails(m['memberId'], memberName),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Badges & Time Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Status:', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isAttended ? Colors.green.shade100 : Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isAttended ? 'Present' : 'Pending',
                          style: TextStyle(
                            color: isAttended ? Colors.green.shade800 : Colors.orange.shade800,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.login, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          const Text('In:', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                      Text(checkInTime, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.logout, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          const Text('Out:', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                      Text(checkOutTime, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Action Button
            SizedBox(
              width: double.infinity,
              height: 45,
              child: _buildActionButton(isAttended, checkOutTime, m['memberId']),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(bool isAttended, String checkOutTime, int memberId) {
    if (!isAttended) {
      return ElevatedButton.icon(
        icon: const Icon(Icons.fingerprint),
        label: const Text('Check In', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF10B981), // Emerald green
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: () => _checkIn(memberId),
      );
    } else if (isAttended && checkOutTime == 'N/A') {
      return ElevatedButton.icon(
        icon: const Icon(Icons.exit_to_app),
        label: const Text('Check Out', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEF4444), // Red
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: () => _checkOut(memberId),
      );
    } else {
      return Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFE2E8F0),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.check_circle, color: Color(0xFF64748B), size: 18),
            SizedBox(width: 8),
            Text('Completed', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold, fontSize: 15)),
          ],
        ),
      );
    }
  }
}
