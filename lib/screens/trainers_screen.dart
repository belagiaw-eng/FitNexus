import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'add_trainer_screen.dart';

class TrainersScreen extends StatefulWidget {
  const TrainersScreen({super.key});

  @override
  _TrainersScreenState createState() => _TrainersScreenState();
}

class _TrainersScreenState extends State<TrainersScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _trainers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTrainers();
  }

  Future<void> _fetchTrainers() async {
    try {
      final data = await _apiService.getTrainers();
      setState(() {
        _trainers = data;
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
      appBar: AppBar(title: const Text('Trainers List')),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).primaryColor,
              ),
            )
          : _trainers.isEmpty
          ? const Center(
              child: Text(
                'No trainers found. Add some!',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _trainers.length,
              itemBuilder: (context, index) {
                final trainer = _trainers[index];
                return _buildTrainerCard(trainer);
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTrainerScreen()),
          );
          if (result == true) {
            setState(() => _isLoading = true);
            _fetchTrainers();
          }
        },
      ),
    );
  }

  Widget _buildTrainerCard(Map<String, dynamic> trainer) {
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
                  backgroundColor: Colors.orange.withValues(alpha: 0.1),
                  child: Image.asset(
                    'assets/images/user.png',
                    width: 30,
                    height: 30,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trainer['name'] ?? 'Unknown Trainer',
                        style: GoogleFonts.rubik(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _getSpecializationName(trainer['specialization']),
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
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
                    if (value == 'Edit') {
                      _editTrainer(trainer);
                    } else if (value == 'Delete') {
                      _deleteTrainer(trainer);
                    }
                  },
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<String>>[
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
                    'assets/icons/message icon.jpg',
                    trainer['email'] ?? 'No Email',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'assets/icons/phone icon.jpg',
                    trainer['phone'] ?? 'No Phone',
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
                    trainer['address'] ?? 'No Address',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    'assets/images/user.png',
                    trainer['dateOfBirth'] ?? 'Unknown',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getSpecializationName(dynamic specId) {
    if (specId == null) return 'General';
    switch (specId.toString()) {
      case '0':
        return 'Bodybuilding';
      case '1':
        return 'Fitness';
      case '2':
        return 'Cardio';
      case '3':
        return 'Crossfit';
      default:
        return 'Specialist';
    }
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

  Future<void> _editTrainer(Map<String, dynamic> trainer) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddTrainerScreen(trainer: trainer)),
    );
    if (result == true) {
      setState(() => _isLoading = true);
      _fetchTrainers();
    }
  }

  Future<void> _deleteTrainer(Map<String, dynamic> trainer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Trainer'),
        content: Text('Are you sure you want to delete trainer ${trainer['name']}?'),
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
        await _apiService.deleteTrainer(trainer['id']);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trainer deleted successfully')),
        );
        _fetchTrainers();
      } catch (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete trainer: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }
}

