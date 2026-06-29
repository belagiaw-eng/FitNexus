import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'add_session_screen.dart';
import 'session_details_screen.dart';

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});

  @override
  _SessionsScreenState createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _sessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSessions();
  }

  Future<void> _fetchSessions() async {
    try {
      final data = await _apiService.getSessions();
      setState(() {
        _sessions = data;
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
      appBar: AppBar(title: const Text('Sessions List')),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).primaryColor,
              ),
            )
          : _sessions.isEmpty
          ? const Center(
              child: Text(
                'No sessions found. Add some!',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _sessions.length,
              itemBuilder: (context, index) {
                final session = _sessions[index];
                return _buildSessionCard(session);
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddSessionScreen()),
          );
          if (result == true) {
            setState(() => _isLoading = true);
            _fetchSessions();
          }
        },
      ),
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> session) {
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
                  backgroundColor: Colors.purple.withValues(alpha: 0.1),
                  child: const Icon(
                    Icons.event_note,
                    size: 30,
                    color: Colors.purple,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session['categoryName'] ?? 'Gym Session',
                        style: GoogleFonts.rubik(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Trainer: ${session['trainerName'] ?? 'Unknown'}',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(session['status']).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    session['status'] ?? 'Active',
                    style: TextStyle(
                      color: _getStatusColor(session['status']),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  icon: Image.asset(
                    'assets/icons/action dots.jpg',
                    width: 24,
                    height: 24,
                  ),
                  onSelected: (value) {
                    if (value == 'View Details') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SessionDetailsScreen(session: session),
                        ),
                      );
                    } else if (value == 'Edit') {
                      _editSession(session);
                    } else if (value == 'Delete') {
                      _deleteSession(session);
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          value: 'View Details',
                          child: ListTile(
                            leading: const Icon(Icons.visibility, color: Colors.blue),
                            title: const Text('View Details'),
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'Edit',
                          child: ListTile(
                            leading: Image.asset(
                              'assets/icons/edit.jpg',
                              width: 20,
                            ),
                            title: const Text('Edit'),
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
                    Icons.calendar_today_outlined,
                    session['dateDisplay'] ?? session['startDate'] ?? 'No Date',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    Icons.access_time_outlined,
                    session['timeRangeDisplay'] ?? 'No Time',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    Icons.group_outlined,
                    'Capacity: ${session['capacity'] ?? 0}',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    Icons.event_available_outlined,
                    'Available: ${session['availableSlots'] ?? 0}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    if (status == 'Upcoming') return Colors.orange;
    if (status == 'Ongoing') return Colors.green;
    if (status == 'Completed') return Colors.grey;
    return Theme.of(context).primaryColor;
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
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

  Future<void> _editSession(Map<String, dynamic> session) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddSessionScreen(session: session)),
    );
    if (result == true) {
      setState(() => _isLoading = true);
      _fetchSessions();
    }
  }

  Future<void> _deleteSession(Map<String, dynamic> session) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Session'),
        content: Text('Are you sure you want to delete session ${session['categoryName'] ?? "Gym Session"}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      try {
        await _apiService.deleteSession(session['id']);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session deleted successfully')),
        );
        _fetchSessions();
      } catch (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete session: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }
}

