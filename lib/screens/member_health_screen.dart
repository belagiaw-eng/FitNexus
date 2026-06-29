import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class MemberHealthScreen extends StatefulWidget {
  final int memberId;
  const MemberHealthScreen({super.key, required this.memberId});

  @override
  _MemberHealthScreenState createState() => _MemberHealthScreenState();
}

class _MemberHealthScreenState extends State<MemberHealthScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _health;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchHealth();
  }

  Future<void> _fetchHealth() async {
    try {
      final data = await _apiService.getMemberHealth(widget.memberId);
      setState(() {
        _health = data;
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
    final primaryColor = Theme.of(context).primaryColor;
    return Scaffold(
      appBar: AppBar(title: const Text('Health Record')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || _health == null
              ? Center(child: Text(_error ?? 'No health record available'))
              : Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.medical_services, color: primaryColor, size: 30),
                              const SizedBox(width: 12),
                              Text(
                                'Physical Health Record',
                                style: GoogleFonts.rubik(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 30),
                          _buildRecordItem('Height', '${_health!['height'] ?? 'N/A'} cm'),
                          _buildRecordItem('Weight', '${_health!['weight'] ?? 'N/A'} kg'),
                          _buildRecordItem('Blood Type', '${_health!['bloodType'] ?? 'N/A'}'),
                          const SizedBox(height: 16),
                          Text(
                            'Medical Notes:',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700]),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: Text(
                              _health!['note']?.toString().isNotEmpty == true
                                  ? _health!['note']
                                  : 'No medical notes provided.',
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _buildRecordItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
        ],
      ),
    );
  }
}
