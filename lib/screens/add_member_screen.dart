import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class AddMemberScreen extends StatefulWidget {
  final Map<String, dynamic>? member;
  const AddMemberScreen({super.key, this.member});

  @override
  _AddMemberScreenState createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  final ImagePicker _picker = ImagePicker();

  XFile? _imageFile;

  // Personal Fields
  String name = '';
  String email = '';
  String phone = '';
  DateTime? _dob;
  String gender = 'Male';

  // Address Fields
  String buildingNumber = '';
  String street = '';
  String city = '';

  // Health Fields
  String height = '';
  String weight = '';
  String bloodType = 'A+';
  String note = '';
  String bodyFat = '';
  String activityLevel = 'LightlyActive';

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.member != null) {
      _loadMemberData();
    }
  }

  Future<void> _loadMemberData() async {
    setState(() => _isLoading = true);
    try {
      final memberId = widget.member!['id'];
      final memberDetails = await _apiService.getMember(memberId);
      
      Map<String, dynamic>? healthDetails;
      try {
        healthDetails = await _apiService.getMemberHealth(memberId);
      } catch (_) {}

      setState(() {
        name = memberDetails['name'] ?? '';
        email = memberDetails['email'] ?? '';
        phone = memberDetails['phone'] ?? '';
        
        final dobStr = memberDetails['dateOfBirth'];
        if (dobStr != null) {
          try {
            _dob = DateTime.parse(dobStr);
          } catch (_) {
            try {
              final parts = dobStr.split('/');
              if (parts.length == 3) {
                _dob = DateTime(int.parse(parts[2]), int.parse(parts[0]), int.parse(parts[1]));
              }
            } catch (_) {}
          }
        }

        gender = memberDetails['gender'] == 'Female' || memberDetails['gender'] == '2' ? 'Female' : 'Male';
        
        final addressStr = memberDetails['address'] ?? '';
        final addressParts = addressStr.split(' - ');
        if (addressParts.length >= 3) {
          buildingNumber = addressParts[0];
          street = addressParts[1];
          city = addressParts[2];
        } else {
          buildingNumber = '1';
          street = addressStr;
          city = '';
        }

        if (healthDetails != null) {
          height = (healthDetails['height'] ?? '').toString();
          weight = (healthDetails['weight'] ?? '').toString();
          bloodType = healthDetails['bloodType'] ?? 'A+';
          note = healthDetails['note'] ?? '';
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load member data: $e'), backgroundColor: Colors.redAccent),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() {
          _imageFile = pickedFile;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  int _activityLevelToInt(String level) {
    switch (level) {
      case 'Sedentary':
        return 1;
      case 'LightlyActive':
        return 2;
      case 'ModeratelyActive':
        return 3;
      case 'VeryActive':
        return 4;
      case 'SuperActive':
        return 5;
      default:
        return 2;
    }
  }

  void _submitForm() async {
    final isEditing = widget.member != null;

    if (!isEditing && _imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a profile photo (Required)'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a Date of Birth (Required)'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isLoading = true);

      try {
        final formattedDob = _dob == null
            ? ''
            : "${_dob!.year.toString().padLeft(4, '0')}-${_dob!.month.toString().padLeft(2, '0')}-${_dob!.day.toString().padLeft(2, '0')}";

        if (isEditing) {
          final Map<String, dynamic> memberData = {
            'Name': name,
            'Email': email,
            'Phone': phone,
            'BuildingNumber': int.tryParse(buildingNumber) ?? 1,
            'Street': street,
            'City': city,
            'Photo': widget.member!['photo'] ?? '',
          };

          await _apiService.updateMember(widget.member!['id'], memberData);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Member updated successfully!')),
          );
        } else {
          final Map<String, dynamic> memberData = {
            'Name': name,
            'Email': email,
            'Phone': phone,
            'DateOfBirth': formattedDob,
            'Gender': gender == 'Male' ? 1 : 2,
            'BuildingNumber': int.tryParse(buildingNumber) ?? 1,
            'Street': street,
            'City': city,
            'HealthViewModel.Height': double.tryParse(height) ?? 170.0,
            'HealthViewModel.Weight': double.tryParse(weight) ?? 70.0,
            'HealthViewModel.BloodType': bloodType,
            'HealthViewModel.Note': note.isEmpty ? 'None' : note,
            'BodyFatPercentage': bodyFat.isNotEmpty ? double.tryParse(bodyFat) : null,
            'ActivityLevel': _activityLevelToInt(activityLevel),
          };

          await _apiService.createMember(memberData, _imageFile!.path);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Member added successfully!')),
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
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime.now().subtract(const Duration(days: 7300)), // ~20 years old
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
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
    final isEditing = widget.member != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Member' : 'Add New Member'),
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
                    // PHOTO SELECTOR (Hide or show preview when editing)
                    if (!isEditing) ...[
                      Center(
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 60,
                              backgroundColor: Colors.grey[200],
                              backgroundImage: _imageFile != null
                                  ? FileImage(File(_imageFile!.path))
                                  : null,
                              child: _imageFile == null
                                  ? Icon(
                                      Icons.person,
                                      size: 60,
                                      color: Colors.grey[400],
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _pickImage,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: primaryColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          'Upload Profile Photo *',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],

                    // SECTION 1: PERSONAL DETAILS
                    _buildSectionHeader('Personal Information'),
                    _buildCard([
                      TextFormField(
                        initialValue: name,
                        decoration: _inputDecoration('Full Name', Icons.person_outline),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Please enter name';
                          if (!RegExp(r'^[a-zA-Z\u0600-\u06FF\s]+$').hasMatch(value)) {
                            return 'Name must contain letters and spaces only';
                          }
                          return null;
                        },
                        onSaved: (value) => name = value!.trim(),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: email,
                        decoration: _inputDecoration('Email Address', Icons.email_outlined),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Please enter email';
                          if (!value.contains('@') || !value.contains('.')) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                        onSaved: (value) => email = value!.trim(),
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
                        onSaved: (value) => phone = value!.trim(),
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
                    ]),

                    const SizedBox(height: 24),

                    // SECTION 2: ADDRESS DETAILS
                    _buildSectionHeader('Address Details'),
                    _buildCard([
                      TextFormField(
                        initialValue: buildingNumber,
                        decoration: _inputDecoration('Building Number', Icons.home_outlined),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Required';
                          if (int.tryParse(value) == null) return 'Must be a number';
                          return null;
                        },
                        onSaved: (value) => buildingNumber = value!,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: street,
                        decoration: _inputDecoration('Street Name', Icons.edit_road),
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Required' : null,
                        onSaved: (value) => street = value!.trim(),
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
                        onSaved: (value) => city = value!.trim(),
                      ),
                    ]),

                    const SizedBox(height: 24),

                    // SECTION 3: HEALTH & FITNESS DETAILS (Only show when creating since PUT doesn't update health details)
                    if (!isEditing) ...[
                      _buildSectionHeader('Health & Fitness Info'),
                      _buildCard([
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                initialValue: height,
                                decoration: _inputDecoration('Height (cm)', Icons.height),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                validator: (value) {
                                  if (value == null || value.isEmpty) return 'Required';
                                  final val = double.tryParse(value);
                                  if (val == null || val < 30 || val > 300) {
                                    return 'Height 30-300';
                                  }
                                  return null;
                                },
                                onSaved: (value) => height = value!,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                initialValue: weight,
                                decoration: _inputDecoration('Weight (kg)', Icons.monitor_weight_outlined),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                validator: (value) {
                                  if (value == null || value.isEmpty) return 'Required';
                                  final val = double.tryParse(value);
                                  if (val == null || val < 1 || val > 500) {
                                    return 'Weight 1-500';
                                  }
                                  return null;
                                },
                                onSaved: (value) => weight = value!,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: bloodType,
                                decoration: _inputDecoration('Blood Type', Icons.bloodtype_outlined),
                                items: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-']
                                    .map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                                onChanged: (newValue) => setState(() => bloodType = newValue!),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                initialValue: bodyFat,
                                decoration: _inputDecoration('Body Fat % (Opt.)', Icons.percent),
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                onSaved: (value) => bodyFat = value ?? '',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          initialValue: activityLevel,
                          decoration: _inputDecoration('Activity Level', Icons.directions_run),
                          items: const [
                            DropdownMenuItem(value: 'Sedentary', child: Text('Sedentary (Office job)')),
                            DropdownMenuItem(value: 'LightlyActive', child: Text('Light Activity (1-3 days/wk)')),
                            DropdownMenuItem(value: 'ModeratelyActive', child: Text('Moderate Activity (3-5 days/wk)')),
                            DropdownMenuItem(value: 'VeryActive', child: Text('Heavy Activity (6-7 days/wk)')),
                            DropdownMenuItem(value: 'SuperActive', child: Text('Athlete (2x/day workouts)')),
                          ],
                          onChanged: (newValue) => setState(() => activityLevel = newValue!),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: note,
                          decoration: _inputDecoration('Health Note (Opt.)', Icons.note_alt_outlined),
                          maxLines: 2,
                          onSaved: (value) => note = value ?? '',
                        ),
                      ]),
                    ],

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
                          isEditing ? 'Update Member' : 'Save Member',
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
