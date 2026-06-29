import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

class SessionDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> session;

  const SessionDetailsScreen({super.key, required this.session});

  @override
  _SessionDetailsScreenState createState() => _SessionDetailsScreenState();
}

class _SessionDetailsScreenState extends State<SessionDetailsScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  Map<String, dynamic>? _sessionDetails;
  List<dynamic> _members = [];
  int? _selectedMemberId;
  bool _isBooking = false;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    try {
      final details = await _apiService.getSession(widget.session['id']);
      final members = await _apiService.getMembers();
      setState(() {
        _sessionDetails = details;
        _members = members;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading details: $e')),
        );
      }
    }
  }

  Future<void> _bookMember() async {
    if (_selectedMemberId == null) return;
    setState(() => _isBooking = true);
    try {
      await _apiService.bookSession(widget.session['id'], _selectedMemberId!);
      if (mounted) {
        // Schedule notification for the booked session's end time
        if (widget.session['endDate'] != null) {
          try {
            final endTime = DateTime.parse(widget.session['endDate'].replaceAll(' ', 'T'));
            NotificationService().scheduleSessionEndNotification(
                widget.session['id'],
                widget.session['description'] ?? 'Session',
                endTime);
          } catch (_) {}
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Member booked successfully!'), backgroundColor: Colors.green),
        );
        _fetchDetails(); // refresh slots
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isBooking = false);
      }
    }
  }

  Color _getStatusColor(String? status) {
    if (status == 'Upcoming') return Colors.orange;
    if (status == 'Ongoing') return Colors.green;
    if (status == 'Completed') return Colors.grey;
    return Colors.green;
  }

  String _formatDateTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final dt = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy\nHH:mm:ss').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  String _calculateDuration(String? start, String? end) {
    if (start == null || end == null) return 'N/A';
    try {
      final s = DateTime.parse(start);
      final e = DateTime.parse(end);
      final diff = e.difference(s);
      final hours = diff.inHours;
      final minutes = diff.inMinutes.remainder(60);
      return '$hours Hours $minutes Minutes';
    } catch (_) {
      return 'N/A';
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _sessionDetails?['status'] ?? widget.session['status'] ?? 'Active';
    final categoryName = _sessionDetails?['categoryName'] ?? widget.session['categoryName'] ?? 'Gym Session';
    final trainerName = _sessionDetails?['trainerName'] ?? widget.session['trainerName'] ?? 'Unknown';
    final capacity = _sessionDetails?['capacity'] ?? widget.session['capacity'] ?? 0;
    final availableSlots = _sessionDetails?['availableSlots'] ?? widget.session['availableSlots'] ?? 0;
    final startDate = _sessionDetails?['startDate'] ?? widget.session['startDate'];
    final endDate = _sessionDetails?['endDate'] ?? widget.session['endDate'];
    final description = _sessionDetails?['description'] ?? widget.session['description'] ?? 'No description provided.';
    
    // In screenshot: "6 / 6 spots" (meaning booked/capacity or just fixed capacity text)
    final spotsText = '$availableSlots / $capacity spots'; // Adhering to the screenshot look

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Session Details'),
        elevation: 0,
        backgroundColor: const Color(0xFF1B5E20), // Dark green
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Top Green Banner
                  Container(
                    width: double.infinity,
                    color: const Color(0xFF1B5E20),
                    padding: const EdgeInsets.only(bottom: 32, top: 16),
                    child: Column(
                      children: [
                        const Icon(Icons.sports_mma, size: 64, color: Colors.white),
                        const SizedBox(height: 8),
                        Text(
                          categoryName,
                          style: GoogleFonts.rubik(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              color: _getStatusColor(status),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Details Container
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Description
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.description_outlined, color: Color(0xFF192252)),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Description',
                                    style: GoogleFonts.rubik(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF192252),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                description,
                                style: TextStyle(color: Colors.grey[800], fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Grid for Trainer, Capacity, Start Time, End Time
                        Row(
                          children: [
                            Expanded(child: _buildInfoCard('Trainer', trainerName)),
                            const SizedBox(width: 16),
                            Expanded(child: _buildInfoCard('Capacity', spotsText)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _buildInfoCard('Start Time', _formatDateTime(startDate))),
                            const SizedBox(width: 16),
                            Expanded(child: _buildInfoCard('End Time', _formatDateTime(endDate))),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Duration
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))
                            ],
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Duration',
                                style: TextStyle(color: Colors.grey[600], fontSize: 14),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _calculateDuration(startDate, endDate),
                                style: GoogleFonts.rubik(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Book Member Section
                        Text(
                          'Book Member Into Session',
                          style: GoogleFonts.rubik(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.blue.shade100, width: 2),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    isExpanded: true,
                                    hint: const Text('-- Select Member --'),
                                    value: _selectedMemberId,
                                    items: _members.map((m) {
                                      return DropdownMenuItem<int>(
                                        value: m['id'],
                                        child: Text(m['name'] ?? m['fullName'] ?? 'Unknown Member'),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      setState(() => _selectedMemberId = val);
                                    },
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: _isBooking ? null : _bookMember,
                              icon: const Icon(Icons.calendar_month, color: Colors.white),
                              label: _isBooking
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Text('Book\nSession', textAlign: TextAlign.center),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1B5E20), // Green like the screenshot
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.rubik(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
