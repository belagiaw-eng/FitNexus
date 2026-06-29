import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'add_member_screen.dart';
import 'member_health_screen.dart';
import 'member_details_screen.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  _MembersScreenState createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _members = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  Future<void> _fetchMembers() async {
    try {
      final data = await _apiService.getMembers();
      setState(() {
        _members = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Members List')),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).primaryColor,
              ),
            )
          : _members.isEmpty
          ? const Center(
              child: Text(
                'No members found. Add some!',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _members.length,
              itemBuilder: (context, index) {
                final member = _members[index];
                return _buildMemberCard(member);
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddMemberScreen()),
          );
          if (result == true) {
            setState(() => _isLoading = true);
            _fetchMembers();
          }
        },
      ),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    final primaryColor = Theme.of(context).primaryColor;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: const Color(0xFFE9ECFF)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: primaryColor.withValues(alpha: 0.1),
                  backgroundImage:
                      member['photo'] != null &&
                          member['photo'].toString().isNotEmpty
                      ? NetworkImage(ApiService.getImageUrl(member['photo'], 'members'))
                      : null,
                  child:
                      (member['photo'] == null ||
                          member['photo'].toString().isEmpty)
                      ? Image.asset(
                          'assets/images/user.png',
                          width: 30,
                          height: 30,
                          color: primaryColor,
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member['name'] ?? 'Unknown Member',
                        style: GoogleFonts.rubik(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        member['planName'] ?? 'No Plan',
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Image.asset(
                    'assets/icons/action dots.jpg',
                    width: 24,
                    height: 24,
                  ),
                  onSelected: (value) {
                    if (value == 'View') {
                      _viewMember(member);
                    } else if (value == 'Edit') {
                      _editMember(member);
                    } else if (value == 'Delete') {
                      _deleteMember(member);
                    } else if (value == 'Health') {
                      _viewHealth(member);
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(
                          value: 'View',
                          child: ListTile(
                            leading: Icon(Icons.visibility),
                            title: Text('View Details'),
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'Edit',
                          child: ListTile(
                            leading: Image.asset(
                              'assets/icons/edit.jpg',
                              width: 20,
                            ),
                            title: const Text('Edit Member'),
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'Delete',
                          child: ListTile(
                            leading: Image.asset(
                              'assets/icons/x-circle 1.jpg',
                              width: 20,
                            ),
                            title: const Text(
                              'Delete',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ),
                        const PopupMenuItem<String>(
                          value: 'Health',
                          child: ListTile(
                            leading: Icon(Icons.favorite, color: Colors.pink),
                            title: Text('Health Data'),
                          ),
                        ),
                      ],
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: Color(0xFFE9ECFF), thickness: 1),
            ),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'assets/icons/message icon.jpg',
                    member['email'] ?? 'No Email',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'assets/icons/phone icon.jpg',
                    member['phone'] ?? 'No Phone',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    'assets/icons/feature icon.jpg',
                    member['address'] ?? 'No Address',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'assets/images/user.png',
                    member['gender'] ?? 'Unknown',
                  ),
                ),
              ],
            ),
            if (member['bmi'] != null || member['tdee'] != null) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(),
              ),
              const Text(
                'Health Record & Fitness',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      'assets/icons/feature icon.jpg',
                      'BMI: ${member['bmi']?.toStringAsFixed(1) ?? "N/A"}',
                    ),
                  ),
                  Expanded(
                    child: _buildInfoItem(
                      'assets/icons/feature icon.jpg',
                      'TDEE: ${member['tdee']?.toStringAsFixed(0) ?? "N/A"}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      'assets/icons/feature icon.jpg',
                      'Weight: ${member['weightKg'] ?? "N/A"} kg',
                    ),
                  ),
                  Expanded(
                    child: _buildInfoItem(
                      'assets/icons/feature icon.jpg',
                      'Calories: ${member['maintenanceCalories']?.toStringAsFixed(0) ?? "N/A"}',
                    ),
                  ),
                ],
              ),
            ],
            if (member['attendanceSummary'] != null) ...[
              const SizedBox(height: 8),
              Text(
                'Attendance: ${member['attendanceSummary']}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String assetPath, String text) {
    return Row(
      children: [
        Image.asset(assetPath, width: 16, height: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.rubik(fontSize: 14, color: Colors.grey[700]),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Future<void> _deleteMember(Map<String, dynamic> member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text('Delete Member'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${member['name']}"?\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!mounted) return;

    // Capture messenger BEFORE the async gap to avoid context-after-await issue
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _isLoading = true);
    try {
      await _apiService.deleteMember(member['id']);
      messenger.showSnackBar(
        SnackBar(
          content: Text('✓  ${member['name']} deleted successfully'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (mounted) _fetchMembers();
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      // Extract a readable message from the exception
      final msg = e.toString().replaceFirst('Exception: ', '');
      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to delete: $msg'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  Future<void> _editMember(Map<String, dynamic> member) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddMemberScreen(member: member)),
    );
    if (result == true) {
      setState(() => _isLoading = true);
      _fetchMembers();
    }
  }

  void _viewMember(Map<String, dynamic> member) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MemberDetailsScreen(memberId: member['id']),
      ),
    );
  }
  void _viewHealth(Map<String, dynamic> member) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MemberHealthScreen(memberId: member['id']),
      ),
    );
  }
}
