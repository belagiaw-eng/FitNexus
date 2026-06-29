import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class AddTrainerScreen extends StatefulWidget {
  final Map<String, dynamic>? trainer;
  const AddTrainerScreen({super.key, this.trainer});

  @override
  _AddTrainerScreenState createState() => _AddTrainerScreenState();
}

class _AddTrainerScreenState extends State<AddTrainerScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  // Trainer Fields
  String name = '';
  String email = '';
  String phone = '';
  DateTime? _dob;
  String gender = 'Male';
  String buildingNumber = '';
  String street = '';
  String city = '';
  String specialization = '1'; // Default: GeneralFitness = 1

  String password = '';
  bool _obscurePassword = true;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.trainer != null) {
      _loadTrainerData();
    }
  }

  Future<void> _loadTrainerData() async {
    setState(() => _isLoading = true);
    try {
      final trainerId = widget.trainer!['id'];
      final trainerDetails = await _apiService.getTrainer(trainerId);
      setState(() {
        name = trainerDetails['name'] ?? '';
        email = trainerDetails['email'] ?? '';
        phone = trainerDetails['phone'] ?? '';
        
        final dobStr = trainerDetails['dateOfBirth'];
        if (dobStr != null) {
          try {
            _dob = DateTime.parse(dobStr);
          } catch (_) {}
        }
        gender = trainerDetails['gender'] == 'Female' || trainerDetails['gender'] == '2' ? 'Female' : 'Male';
        specialization = (trainerDetails['specialization'] ?? '1').toString();
        buildingNumber = (trainerDetails['buildingNumber'] ?? '1').toString();
        street = trainerDetails['street'] ?? '';
        city = trainerDetails['city'] ?? '';
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load trainer data: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  int _specializationToInt(String spec) {
    return int.tryParse(spec) ?? 1;
  }

  void _submitForm() async {
    final isEditing = widget.trainer != null;

    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Date of Birth (Required)'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isLoading = true);

      try {
        final formattedDob = "${_dob!.year.toString().padLeft(4, '0')}-${_dob!.month.toString().padLeft(2, '0')}-${_dob!.day.toString().padLeft(2, '0')}";

        final Map<String, dynamic> trainerData = {
          'Name': name.trim(),
          'Email': email.trim(),
          'Phone': phone.trim(),
          'DateOfBirth': formattedDob,
          'Gender': gender == 'Male' ? 1 : 2,
          'BuildingNumber': int.tryParse(buildingNumber) ?? 1,
          'Street': street.trim(),
          'City': city.trim(),
          'Specialization': _specializationToInt(specialization),
        };

        if (!isEditing) {
          trainerData['Password'] = password;
        }

        if (isEditing) {
          await _apiService.updateTrainer(widget.trainer!['id'], trainerData);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Trainer updated successfully!')),
          );
        } else {
          await _apiService.createTrainer(trainerData);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Trainer added successfully!')),
          );
        }

        if (!mounted) return;
        Navigator.pop(context, true); // Return true to refresh list
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.redAccent,
          ),
        );
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime.now().subtract(const Duration(days: 9125)), // ~25 years old
      firstDate: DateTime(1900),
      lastDate: DateTime.now().subtract(const Duration(days: 5840)), // At least 16 years old
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _dob) {
      setState(() {
        _dob = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final isEditing = widget.trainer != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Trainer' : 'Add New Trainer'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // SECTION 1: PERSONAL DETAILS
                    _buildSectionHeader('Personal Information'),
                    _buildCard([
                      TextFormField(
                        initialValue: name,
                        decoration: _inputDecoration('Full Name', Icons.person_outline),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Please enter name';
                          if (value.trim().length < 2 || value.trim().length > 50) {
                            return 'Name must be between 2 and 50 characters';
                          }
                          if (!RegExp(r'^[a-zA-Z\u0600-\u06FF\s]+$').hasMatch(value)) {
                            return 'Name must contain letters and spaces only';
                          }
                          return null;
                        },
                        onSaved: (value) => name = value!,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: email,
                        decoration: _inputDecoration('Email Address', Icons.email_outlined),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Please enter email';
                          if (value.trim().length < 5 || value.trim().length > 100) {
                            return 'Email must be between 5 and 100 characters';
                          }
                          if (!value.contains('@') || !value.contains('.')) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                        onSaved: (value) => email = value!,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: phone,
                        decoration: _inputDecoration('Phone Number', Icons.phone_android),
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Please enter phone';
                          if (!RegExp(r'^(010|011|012|015)\d{8}').hasMatch(value)) {
                            return 'Invalid Egyptian phone number (e.g. 01012345678)';
                          }
                          return null;
                        },
                        onSaved: (value) => phone = value!,
                      ),
                      const SizedBox(height: 16),
                      // DATE OF BIRTH PICKER
                      InkWell(
                        onTap: isEditing ? null : () => _selectDate(context),
                        child: InputDecorator(
                          decoration: _inputDecoration('Date of Birth', Icons.calendar_today),
                          child: Text(
                            _dob == null
                                ? 'Select Date'
                                : "${_dob!.day}/${_dob!.month}/${_dob!.year}",
                            style: TextStyle(
                              fontSize: 16,
                              color: _dob == null ? Colors.grey[600] : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: gender,
                        decoration: _inputDecoration('Gender', Icons.wc),
                        items: ['Male', 'Female'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: isEditing ? null : (newValue) => setState(() => gender = newValue!),
                      ),
                      if (!isEditing) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock_outline, color: Theme.of(context).primaryColor),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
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
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Please enter password';
                            if (value.length < 6) return 'Password must be at least 6 characters';
                            return null;
                          },
                          onSaved: (value) => password = value!,
                        ),
                      ],
                    ]),

                    const SizedBox(height: 24),

                    // SECTION 2: SPECIALIZATION
                    _buildSectionHeader('Professional Specialty'),
                    _buildCard([
                      DropdownButtonFormField<String>(
                        initialValue: specialization,
                        decoration: _inputDecoration('Specialization', Icons.star_border),
                        items: const [
                          DropdownMenuItem(value: '0', child: Text('Bodybuilding')),
                          DropdownMenuItem(value: '1', child: Text('General Fitness')),
                          DropdownMenuItem(value: '2', child: Text('Yoga')),
                          DropdownMenuItem(value: '3', child: Text('Boxing')),
                          DropdownMenuItem(value: '4', child: Text('CrossFit')),
                        ],
                        onChanged: (newValue) => setState(() => specialization = newValue!),
                      ),
                    ]),

                    const SizedBox(height: 24),

                    // SECTION 3: ADDRESS DETAILS
                    _buildSectionHeader('Address Details'),
                    _buildCard([
                      TextFormField(
                        initialValue: buildingNumber,
                        decoration: _inputDecoration('Building Number', Icons.home_outlined),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Required';
                          final val = int.tryParse(value);
                          if (val == null || val < 1 || val > 9000) {
                            return 'Building number must be between 1 and 9000';
                          }
                          return null;
                        },
                        onSaved: (value) => buildingNumber = value!,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: street,
                        decoration: _inputDecoration('Street Name', Icons.edit_road),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Required';
                          if (value.trim().length < 2 || value.trim().length > 30) {
                            return 'Street name must be between 2 and 30 characters';
                          }
                          return null;
                        },
                        onSaved: (value) => street = value!,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: city,
                        decoration: _inputDecoration('City', Icons.location_city),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Required';
                          if (!RegExp(r'^[a-zA-Z\u0600-\u06FF\s]+$').hasMatch(value)) {
                            return 'City must contain letters only';
                          }
                          return null;
                        },
                        onSaved: (value) => city = value!,
                      ),
                    ]),

                    const SizedBox(height: 40),

                    // SUBMIT BUTTON
                    SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: _submitForm,
                        child: Text(
                          isEditing ? 'Update Trainer' : 'Save Trainer',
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
