import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class AddSessionScreen extends StatefulWidget {
  final Map<String, dynamic>? session;
  const AddSessionScreen({super.key, this.session});

  @override
  _AddSessionScreenState createState() => _AddSessionScreenState();
}

class _AddSessionScreenState extends State<AddSessionScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  List<dynamic> _trainers = [];
  List<dynamic> _categories = [];
  bool _isLoadingDropdowns = true;
  bool _isSaving = false;

  // Form Fields
  String _description = '';
  int _capacity = 10;
  DateTime _startDate = DateTime.now().add(const Duration(hours: 1));
  DateTime _endDate = DateTime.now().add(const Duration(hours: 2));
  int? _selectedTrainerId;
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _fetchDropdownData();
  }

  Future<void> _fetchDropdownData() async {
    try {
      final trainersData = await _apiService.getSessionTrainers();
      final categoriesData = await _apiService.getSessionCategories();

      Map<String, dynamic>? sessionDetails;
      if (widget.session != null) {
        sessionDetails = await _apiService.getSession(widget.session!['id']);
      }

      setState(() {
        _trainers = trainersData;
        _categories = categoriesData;
        
        if (widget.session != null && sessionDetails != null) {
          _selectedTrainerId = sessionDetails['trainerId'];
          _selectedCategoryId = sessionDetails['categoryId'];
          _description = sessionDetails['description'] ?? '';
          _capacity = sessionDetails['capacity'] ?? 10;
          
          final startStr = sessionDetails['startDate'];
          final endStr = sessionDetails['endDate'];
          if (startStr != null) {
            _startDate = DateTime.parse(startStr);
          }
          if (endStr != null) {
            _endDate = DateTime.parse(endStr);
          }
        } else {
          if (_trainers.isNotEmpty) {
            _selectedTrainerId = _trainers[0]['id'];
          }
          if (_categories.isNotEmpty) {
            _selectedCategoryId = _categories[0]['id'];
          }
        }
        _isLoadingDropdowns = false;
      });
    } catch (e) {
      setState(() => _isLoadingDropdowns = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading trainers/categories: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _selectStartDateTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_startDate),
      );

      if (pickedTime != null) {
        setState(() {
          _startDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
          // Set end date to 1 hour after start date by default
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(hours: 1));
          }
        });
      }
    }
  }

  Future<void> _selectEndDateTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_endDate),
      );

      if (pickedTime != null) {
        setState(() {
          _endDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  void _submitForm() async {
    final isEditing = widget.session != null;

    if (_selectedTrainerId == null || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a valid trainer and category.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_endDate.isBefore(_startDate) || _endDate.isAtSameMomentAs(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End date/time must be after start date/time.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isSaving = true);

      try {
        final sessionData = {
          'CategoryId': _selectedCategoryId,
          'TrainerId': _selectedTrainerId,
          'Description': _description.trim(),
          'Capacity': _capacity,
          'StartDate': _startDate.toIso8601String(),
          'EndDate': _endDate.toIso8601String(),
        };

        if (isEditing) {
          await _apiService.updateSession(widget.session!['id'], sessionData);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Session updated successfully!')),
          );
        } else {
          await _apiService.createSession(sessionData);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Session added successfully!')),
          );
        }

        Navigator.pop(context, true); // Return true to refresh list
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.redAccent,
          ),
        );
      } finally {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final isEditing = widget.session != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Session' : 'Add New Session'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoadingDropdowns
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : _isSaving
              ? Center(child: CircularProgressIndicator(color: primaryColor))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSectionHeader('Session Details'),
                        _buildCard([
                          // CATEGORY DROPDOWN
                          DropdownButtonFormField<int>(
                            initialValue: _selectedCategoryId,
                            decoration: _inputDecoration('Category', Icons.category_outlined),
                            items: _categories.map<DropdownMenuItem<int>>((cat) {
                              return DropdownMenuItem<int>(
                                value: cat['id'],
                                child: Text(cat['name']),
                              );
                            }).toList(),
                            onChanged: isEditing ? null : (val) => setState(() => _selectedCategoryId = val),
                            validator: (val) => val == null ? 'Category is required' : null,
                          ),
                          const SizedBox(height: 16),

                          // TRAINER DROPDOWN
                          DropdownButtonFormField<int>(
                            initialValue: _selectedTrainerId,
                            decoration: _inputDecoration('Trainer', Icons.sports_outlined),
                            items: _trainers.map<DropdownMenuItem<int>>((trainer) {
                              return DropdownMenuItem<int>(
                                value: trainer['id'],
                                child: Text(trainer['name']),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedTrainerId = val),
                            validator: (val) => val == null ? 'Trainer is required' : null,
                          ),
                          const SizedBox(height: 16),

                          // CAPACITY (1-25 required by backend)
                          TextFormField(
                            initialValue: _capacity.toString(),
                            decoration: _inputDecoration('Capacity (Max 25)', Icons.people_outline),
                            keyboardType: TextInputType.number,
                            enabled: !isEditing, // Disable capacity edit if editing
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Capacity is required';
                              final val = int.tryParse(value);
                              if (val == null || val < 1 || val > 25) {
                                return 'Capacity must be between 1 and 25';
                              }
                              return null;
                            },
                            onSaved: (value) => _capacity = int.parse(value!),
                          ),
                        ]),

                        const SizedBox(height: 24),

                        _buildSectionHeader('Schedule (Date & Time)'),
                        _buildCard([
                          // START DATE & TIME
                          InkWell(
                            onTap: () => _selectStartDateTime(context),
                            child: InputDecorator(
                              decoration: _inputDecoration('Start Date & Time', Icons.calendar_today_outlined),
                              child: Text(
                                "${_startDate.day}/${_startDate.month}/${_startDate.year}   ${_startDate.hour.toString().padLeft(2, '0')}:${_startDate.minute.toString().padLeft(2, '0')}",
                                style: const TextStyle(fontSize: 16, color: Colors.black87),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // END DATE & TIME
                          InkWell(
                            onTap: () => _selectEndDateTime(context),
                            child: InputDecorator(
                              decoration: _inputDecoration('End Date & Time', Icons.calendar_today),
                              child: Text(
                                "${_endDate.day}/${_endDate.month}/${_endDate.year}   ${_endDate.hour.toString().padLeft(2, '0')}:${_endDate.minute.toString().padLeft(2, '0')}",
                                style: const TextStyle(fontSize: 16, color: Colors.black87),
                              ),
                            ),
                          ),
                        ]),

                        const SizedBox(height: 24),

                        _buildSectionHeader('Session Description'),
                        _buildCard([
                          // DESCRIPTION (10-500 characters required by backend)
                          TextFormField(
                            initialValue: _description,
                            decoration: _inputDecoration('Description (Min. 10 chars)', Icons.description_outlined),
                            maxLines: 4,
                            maxLength: 500,
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Description is required';
                              if (value.trim().length < 10) {
                                return 'Description must be at least 10 characters (Current: ${value.trim().length})';
                              }
                              return null;
                            },
                            onSaved: (value) => _description = value!,
                          ),
                        ]),

                        const SizedBox(height: 35),

                        // SAVE SESSION BUTTON
                        SizedBox(
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30)),
                            ),
                            onPressed: _submitForm,
                            child: Text(
                              isEditing ? 'Update Session' : 'Save Session',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
      child: Text(
        title,
        style: GoogleFonts.rubik(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: const Color(0xFFE9ECFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Theme.of(context).primaryColor),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE9ECFF)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE9ECFF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 1.5),
      ),
      filled: true,
      fillColor: const Color(0xFFFCFDFF),
    );
  }
}
