import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();

  // Input Controllers
  String _gender = 'Male';
  final TextEditingController _ageController = TextEditingController(text: '25');
  final TextEditingController _weightController = TextEditingController(text: '70');
  final TextEditingController _heightController = TextEditingController(text: '175');
  final TextEditingController _bodyFatController = TextEditingController();
  String _activityLevel = 'Moderate';

  // Calculator results (State variables)
  bool _loading = false;
  bool _calculated = false;
  double _bmr = 0.0;
  double _tdee = 0.0;
  double _bmi = 0.0;
  String _bmiCategory = 'Normal';
  Map<String, double> _activityCalories = {};
  Map<String, double> _idealWeights = {};
  
  // Macros tab state ('Maintenance', 'Cutting', 'Bulking')
  String _macroTab = 'Maintenance';

  final List<String> _activityLevels = [
    'Sedentary',
    'Light',
    'Moderate',
    'Heavy',
    'Athlete'
  ];

  @override
  void dispose() {
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _bodyFatController.dispose();
    super.dispose();
  }

  void _calculateStats() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _calculated = false;
    });

    // High-fidelity calculation and transition simulation (900ms)
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;

      final weight = double.tryParse(_weightController.text) ?? 70.0;
      final height = double.tryParse(_heightController.text) ?? 175.0;
      final age = int.tryParse(_ageController.text) ?? 25;
      final bodyFat = double.tryParse(_bodyFatController.text);

      // BMR Calculation (Katch-McArdle if body fat is provided, else Mifflin-St Jeor)
      double bmrVal;
      if (bodyFat != null && bodyFat > 0) {
        double leanMass = weight * (1 - (bodyFat / 100));
        bmrVal = 370 + (21.6 * leanMass);
      } else {
        if (_gender == 'Male') {
          bmrVal = (10 * weight) + (6.25 * height) - (5 * age) + 5;
        } else {
          bmrVal = (10 * weight) + (6.25 * height) - (5 * age) - 161;
        }
      }

      // Activity Multiplier
      double multiplier = 1.2;
      if (_activityLevel == 'Sedentary') multiplier = 1.2;
      if (_activityLevel == 'Light') multiplier = 1.375;
      if (_activityLevel == 'Moderate') multiplier = 1.55;
      if (_activityLevel == 'Heavy') multiplier = 1.725;
      if (_activityLevel == 'Athlete') multiplier = 1.9;

      final tdeeVal = bmrVal * multiplier;

      // BMI
      final heightMeters = height / 100.0;
      final bmiVal = weight / (heightMeters * heightMeters);

      String bmiCat;
      if (bmiVal < 18.5) {
        bmiCat = 'Underweight';
      } else if (bmiVal < 25) {
        bmiCat = 'Normal';
      } else if (bmiVal < 30) {
        bmiCat = 'Overweight';
      } else {
        bmiCat = 'Obese';
      }

      // All Activity Levels matching the website BLL exactly
      final Map<String, double> allLevels = {
        'Basal Metabolic Rate': bmrVal,
        'Sedentary': bmrVal * 1.2,
        'Light Exercise': bmrVal * 1.375,
        'Moderate Exercise': bmrVal * 1.55,
        'Heavy Exercise': bmrVal * 1.725,
        'Athlete': bmrVal * 1.9,
      };

      // Ideal Weight Formulas (Hamwi and Devine)
      final heightInches = height / 2.54;
      double hamwi = 0;
      double devine = 0;
      if (_gender == 'Male') {
        hamwi = 48 + (2.7 * (heightInches - 60));
        devine = 50 + (2.3 * (heightInches - 60));
      } else {
        hamwi = 45.5 + (2.2 * (heightInches - 60));
        devine = 45.5 + (2.3 * (heightInches - 60));
      }

      setState(() {
        _bmr = bmrVal;
        _tdee = tdeeVal;
        _bmi = bmiVal;
        _bmiCategory = bmiCat;
        _activityCalories = allLevels;
        _idealWeights = {
          'Hamwi': hamwi > 30 ? hamwi.roundToDouble() : 50.0,
          'Devine': devine > 30 ? devine.roundToDouble() : 52.0,
        };
        _calculated = true;
        _loading = false;
      });

      try {
        final auth = Provider.of<AuthProvider>(context, listen: false);
        if (auth.role == 'Member') {
          int activityEnum = 3;
          if (_activityLevel == 'Sedentary') activityEnum = 1;
          else if (_activityLevel == 'Light') activityEnum = 2;
          else if (_activityLevel == 'Moderate') activityEnum = 3;
          else if (_activityLevel == 'Heavy') activityEnum = 4;
          else if (_activityLevel == 'Athlete') activityEnum = 5;

          int genderEnum = _gender == 'Male' ? 1 : 2;

          ApiService().saveCalorieCalculation({
            'memberId': auth.memberId,
            'age': age,
            'gender': genderEnum,
            'heightCm': height,
            'weightKg': weight,
            'activityLevel': activityEnum,
            'bodyFatPercentage': ?bodyFat,
          }).then((_) {
            debugPrint('Calorie calculation saved successfully');
          }).catchError((e) {
            debugPrint('Failed to save calorie calculation: $e');
          });
        }
      } catch (e) {
        debugPrint('Error saving calculation: $e');
      }
    });

  }

  String _formatNumber(double val) {
    final intVal = val.round();
    final s = intVal.toString();
    if (s.length <= 3) return s;
    final pattern = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return s.replaceAllMapped(pattern, (match) => '${match[1]},');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'TDEE Calculator',
          style: GoogleFonts.rubik(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0A2A), Color(0xFF12124A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    'TDEE Calculator',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.rubik(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Track your calories like a pro 💪',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.rubik(
                      fontSize: 16,
                      color: const Color(0xFFAAB0FF),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildInputsCard(),
                  if (_loading) ...[
                    const SizedBox(height: 24),
                    _buildLoadingState(),
                  ],
                  if (_calculated && !_loading) ...[
                    const SizedBox(height: 24),
                    _buildResultsSummaryCard(),
                    const SizedBox(height: 24),
                    _buildActivityLevelsCard(),
                    const SizedBox(height: 24),
                    _buildMacrosCard(),
                    const SizedBox(height: 24),
                    _buildIdealWeightCard(),
                    const SizedBox(height: 24),
                    _buildBMIScoreCard(),
                    const SizedBox(height: 24),
                  ]
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xE614143C), // 90% opacity deep dark violet-blue
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF2D2D80)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Gender
          Text(
            'Gender',
            style: GoogleFonts.rubik(
              color: const Color(0xFFDCDCFF),
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _buildGenderButton('Male', '♂ Male')),
              const SizedBox(width: 12),
              Expanded(child: _buildGenderButton('Female', '♀ Female')),
            ],
          ),
          const SizedBox(height: 20),

          // Age
          Text(
            'Age',
            style: GoogleFonts.rubik(
              color: const Color(0xFFDCDCFF),
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _ageController,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.number,
            decoration: _inputDecoration('e.g. 25'),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Required';
              final v = int.tryParse(val);
              if (v == null || v < 1 || v > 120) return 'Invalid age';
              return null;
            },
          ),
          const SizedBox(height: 20),

          // Height and Weight row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Height (cm)',
                      style: GoogleFonts.rubik(
                        color: const Color(0xFFDCDCFF),
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _heightController,
                      style: const TextStyle(color: Colors.white),
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('e.g. 175'),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        final v = double.tryParse(val);
                        if (v == null || v < 30 || v > 300) return 'Invalid height';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weight (kg)',
                      style: GoogleFonts.rubik(
                        color: const Color(0xFFDCDCFF),
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _weightController,
                      style: const TextStyle(color: Colors.white),
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('e.g. 70'),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        final v = double.tryParse(val);
                        if (v == null || v < 1 || v > 500) return 'Invalid weight';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Body Fat
          Row(
            children: [
              Text(
                'Body Fat % ',
                style: GoogleFonts.rubik(
                  color: const Color(0xFFDCDCFF),
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              Text(
                '(optional)',
                style: GoogleFonts.rubik(
                  color: const Color(0xFF8D93C9),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _bodyFatController,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.number,
            decoration: _inputDecoration('e.g. 15'),
            validator: (val) {
              if (val != null && val.isNotEmpty) {
                final v = double.tryParse(val);
                if (v == null || v < 1 || v > 90) return 'Must be between 1 and 90%';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),

          // Activity Level
          Text(
            'Activity Level',
            style: GoogleFonts.rubik(
              color: const Color(0xFFDCDCFF),
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _activityLevel,
            dropdownColor: const Color(0xFF1A1A4A),
            style: GoogleFonts.rubik(color: Colors.white, fontSize: 16),
            iconEnabledColor: const Color(0xFFDCDCFF),
            decoration: _inputDecoration(''),
            items: _activityLevels.map((level) {
              return DropdownMenuItem(
                value: level,
                child: Text(level),
              );
            }).toList(),
            onChanged: (val) => setState(() => _activityLevel = val!),
          ),
          const SizedBox(height: 28),

          // Submit Button
          Container(
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2F5CFF), Color(0xFF6B3BFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2F5CFF).withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _loading ? null : _calculateStats,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Calculate My TDEE ⚡',
                style: GoogleFonts.rubik(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderButton(String value, String label) {
    final isSelected = _gender == value;
    return GestureDetector(
      onTap: () => setState(() => _gender = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF2F5CFF), Color(0xFF6B3BFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : const Color(0xFF1A1A4A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFF2D2D80),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.rubik(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String placeholder) {
    return InputDecoration(
      hintText: placeholder,
      hintStyle: const TextStyle(color: Color(0xFF9CA3D3)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2D2D80)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2D2D80)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF4A6BFF), width: 1.5),
      ),
      filled: true,
      fillColor: const Color(0xFF1A1A4A),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF222259).withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0x385B6EFF)),
          ),
          child: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5B6EFF)),
                ),
              ),
              const SizedBox(width: 14),
              Text(
                'Calculating your calories...',
                style: GoogleFonts.rubik(
                  color: const Color(0xFFDBE0FF),
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const PulseSkeleton(),
      ],
    );
  }

  Widget _buildResultsSummaryCard() {
    final weeklyCals = _tdee * 7;
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2F5CFF), Color(0xFF6B3BFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2F5CFF).withValues(alpha: 0.25),
            blurRadius: 30,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        children: [
          Text(
            'YOUR STATS',
            style: GoogleFonts.rubik(
              color: Colors.white.withValues(alpha: 0.8),
              fontWeight: FontWeight.w800,
              letterSpacing: 2.0,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Your Maintenance Calories',
            style: GoogleFonts.rubik(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _formatNumber(_tdee),
            style: GoogleFonts.rubik(
              fontSize: 56,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.1,
            ),
          ),
          Text(
            'calories per day',
            style: GoogleFonts.rubik(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${_formatNumber(weeklyCals)} calories per week',
            style: GoogleFonts.rubik(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _buildMiniStat('BMR', _formatNumber(_bmr))),
              const SizedBox(width: 8),
              Expanded(child: _buildMiniStat('BMI', _bmi.toStringAsFixed(1))),
              const SizedBox(width: 8),
              Expanded(child: _buildMiniStat('Category', _bmiCategory)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.rubik(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            textAlign: TextAlign.center,
            style: GoogleFonts.rubik(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityLevelsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xE614143C),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF2D2D80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Calories by Activity Level',
            style: GoogleFonts.rubik(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          _buildActivityBar('Basal Metabolic Rate', _activityCalories['Basal Metabolic Rate'] ?? 0),
          _buildActivityBar('Sedentary', _activityCalories['Sedentary'] ?? 0),
          _buildActivityBar('Light Exercise', _activityCalories['Light Exercise'] ?? 0),
          _buildActivityBar('Moderate Exercise', _activityCalories['Moderate Exercise'] ?? 0),
          _buildActivityBar('Heavy Exercise', _activityCalories['Heavy Exercise'] ?? 0),
          _buildActivityBar('Athlete', _activityCalories['Athlete'] ?? 0),
        ],
      ),
    );
  }

  Widget _buildActivityBar(String title, double value) {
    final maxCal = _activityCalories['Athlete'] ?? 3000.0;
    final ratio = maxCal > 0 ? (value / maxCal) : 0.5;

    // A row is selected if the difference from _tdee is very small (< 1)
    final isSelected = (value - _tdee).abs() < 1;

    final Color labelColor = isSelected ? const Color(0xFF7C92FF) : const Color(0xFFE9EBFF);
    final Color valueColor = isSelected ? const Color(0xFF7C92FF) : const Color(0xFFB7BCE2);
    final FontWeight fontWeight = isSelected ? FontWeight.bold : FontWeight.w500;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.rubik(
                  color: labelColor,
                  fontWeight: fontWeight,
                  fontSize: 14,
                ),
              ),
              Text(
                '${_formatNumber(value)} kcal/day',
                style: GoogleFonts.rubik(
                  color: valueColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                Container(height: 12, color: const Color(0xFF26265B)),
                FractionallySizedBox(
                  widthFactor: ratio,
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(colors: [Color(0xFF2F5CFF), Color(0xFF6B3BFF)])
                          : const LinearGradient(colors: [Color(0xFF5A5F8F), Color(0xFF5A5F8F)]),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacrosCard() {
    double targetedCalories = _tdee;
    String tagLine = 'Stay at your current weight';
    if (_macroTab == 'Cutting') {
      targetedCalories = _tdee - 500;
      tagLine = 'Fat loss target';
    } else if (_macroTab == 'Bulking') {
      targetedCalories = _tdee + 500;
      tagLine = 'Muscle gain target';
    }

    final proteinG = ((targetedCalories * 0.30) / 4).round();
    final fatsG = ((targetedCalories * 0.35) / 9).round();
    final carbsG = ((targetedCalories * 0.35) / 4).round();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xE614143C),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF2D2D80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _buildMacroTabButton('Maintenance')),
              const SizedBox(width: 8),
              Expanded(child: _buildMacroTabButton('Cutting')),
              const SizedBox(width: 8),
              Expanded(child: _buildMacroTabButton('Bulking')),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            '${_formatNumber(targetedCalories)} Calories/day',
            style: GoogleFonts.rubik(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tagLine,
            style: GoogleFonts.rubik(color: const Color(0xFFA9AFD9), fontSize: 14),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildMacroGramCard(
                  'Protein',
                  '$proteinG g',
                  const Color(0xFF2979FF),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMacroGramCard(
                  'Fats',
                  '$fatsG g',
                  const Color(0xFF7C4DFF),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMacroGramCard(
                  'Carbs',
                  '$carbsG g',
                  const Color(0xFF00E5FF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF22244C),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFF2D2D80)),
              ),
              child: Text(
                'Ratio: 30/35/35',
                style: GoogleFonts.rubik(
                  color: const Color(0xFF9FB0FF),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                Text(
                  'Macros Breakdown',
                  style: GoogleFonts.rubik(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 180,
                  width: 180,
                  child: CustomPaint(
                    painter: DoughnutPainter(
                      proteinPercent: 0.30,
                      fatsPercent: 0.35,
                      carbsPercent: 0.35,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '$_macroTab macros',
                  style: GoogleFonts.rubik(
                    color: const Color(0xFFA9AFD9),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem('Protein', const Color(0xFF2979FF)),
              const SizedBox(width: 16),
              _buildLegendItem('Fats', const Color(0xFF7C4DFF)),
              const SizedBox(width: 16),
              _buildLegendItem('Carbs', const Color(0xFF00E5FF)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.rubik(color: const Color(0xFFA9AFD9), fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildMacroTabButton(String tabName) {
    final isSelected = _macroTab == tabName;
    return GestureDetector(
      onTap: () => setState(() => _macroTab = tabName),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF2F5CFF), Color(0xFF6B3BFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : const Color(0xFF1A1A4A),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          tabName,
          style: GoogleFonts.rubik(
            color: Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildMacroGramCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A4A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E3270)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.rubik(color: const Color(0xFFA9AFD9), fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.rubik(color: color, fontSize: 22, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }

  Widget _buildIdealWeightCard() {
    final hamwi = _idealWeights['Hamwi']?.round() ?? 0;
    final devine = _idealWeights['Devine']?.round() ?? 0;
    final minW = math.min(hamwi, devine);
    final maxW = math.max(hamwi, devine);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xE614143C),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF2D2D80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ideal Weight',
            style: GoogleFonts.rubik(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Estimated range: $minW - $maxW kg',
            style: GoogleFonts.rubik(color: const Color(0xFFCFD3FF), fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),
          _buildIdealFormulaRow('Hamwi Formula', '$hamwi kg'),
          const SizedBox(height: 12),
          _buildIdealFormulaRow('Devine Formula', '$devine kg'),
        ],
      ),
    );
  }

  Widget _buildIdealFormulaRow(String formulaName, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A4A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2E3270)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            formulaName,
            style: GoogleFonts.rubik(color: const Color(0xFFDBE0FF), fontSize: 15, fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: GoogleFonts.rubik(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _buildBMIScoreCard() {
    final score = _bmi.toStringAsFixed(1);
    final category = _bmiCategory;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xE614143C),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF2D2D80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'BMI Score: $score',
            style: GoogleFonts.rubik(
              fontSize: 20,
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your BMI is $score, which means you are classified as $category.',
            style: GoogleFonts.rubik(color: const Color(0xFFC9CDF0), fontSize: 15, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 24),
          _buildBMIRangeItem('18.5 or less', 'Underweight', category == 'Underweight', const Color(0xFFFFB74D), Colors.black),
          const SizedBox(height: 10),
          _buildBMIRangeItem('18.5 – 24.99', 'Normal Weight', category == 'Normal', const Color(0xFF4CAF50), Colors.white),
          const SizedBox(height: 10),
          _buildBMIRangeItem('25 – 29.99', 'Overweight', category == 'Overweight', const Color(0xFFFF9800), Colors.white),
          const SizedBox(height: 10),
          _buildBMIRangeItem('30+', 'Obese', category == 'Obese', const Color(0xFFF44336), Colors.white),
        ],
      ),
    );
  }

  Widget _buildBMIRangeItem(
    String rangeText,
    String label,
    bool isCurrent,
    Color activeColor,
    Color activeTextColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isCurrent ? activeColor : const Color(0xFF1A1A4A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrent ? activeColor : const Color(0xFF2E3270),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            rangeText,
            style: GoogleFonts.rubik(
              color: isCurrent ? activeTextColor : const Color(0xFFDBE0FF),
              fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
              fontSize: 14,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.rubik(
              color: isCurrent ? activeTextColor : const Color(0xFFDBE0FF),
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Shimmering Skeleton Loader
class PulseSkeleton extends StatefulWidget {
  const PulseSkeleton({super.key});

  @override
  State<PulseSkeleton> createState() => _PulseSkeletonState();
}

class _PulseSkeletonState extends State<PulseSkeleton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 0.7).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF181846),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0x2E5B6EFF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 24,
                  width: 150,
                  decoration: BoxDecoration(
                    color: const Color(0xFF23235A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 16,
                  width: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFF23235A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: List.generate(3, (index) => Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: index == 2 ? 0 : 12),
                      height: 90,
                      decoration: BoxDecoration(
                        color: const Color(0xFF23235A),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  )),
                ),
                const SizedBox(height: 24),
                Container(
                  height: 16,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF23235A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 16,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF23235A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Doughnut Chart Painter for Macros Ratio
class DoughnutPainter extends CustomPainter {
  final double proteinPercent;
  final double fatsPercent;
  final double carbsPercent;

  DoughnutPainter({
    required this.proteinPercent,
    required this.fatsPercent,
    required this.carbsPercent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width / 2, size.height / 2);
    final strokeWidth = radius * 0.35;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    double startAngle = -math.pi / 2;

    // Protein (30%) - Blue
    paint.color = const Color(0xFF2979FF);
    double sweepAngle = 2 * math.pi * proteinPercent;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
    startAngle += sweepAngle;

    // Fats (35%) - Purple
    paint.color = const Color(0xFF7C4DFF);
    sweepAngle = 2 * math.pi * fatsPercent;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
    startAngle += sweepAngle;

    // Carbs (35%) - Cyan
    paint.color = const Color(0xFF00E5FF);
    sweepAngle = 2 * math.pi * carbsPercent;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
