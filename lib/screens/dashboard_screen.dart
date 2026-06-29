import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboard();
  }

  Future<void> _fetchDashboard() async {
    try {
      final data = await _apiService.getDashboardData();
      setState(() {
        _dashboardData = data;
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
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Image.asset('assets/logos/logo.jpg', height: 40),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, size: 28),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      drawer: _buildDrawer(primaryColor),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor))
          : _dashboardData == null
              ? const Center(child: Text('Failed to load data.'))
              : RefreshIndicator(
                  color: primaryColor,
                  onRefresh: _fetchDashboard,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // HERO SECTION (INTEGRATED FROM HOME SCREEN WITH UPDATED TEXT/IMAGES)
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                text: TextSpan(
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall
                                      ?.copyWith(
                                        fontSize: 34,
                                        color: Colors.black87,
                                        fontWeight: FontWeight.bold,
                                      ),
                                  children: [
                                    const TextSpan(text: 'Your body can\n'),
                                    TextSpan(
                                      text: 'stand almost\n',
                                      style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                                    ),
                                    const TextSpan(text: 'anything'),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Bolded text as requested (color: Colors.black87, fontWeight: FontWeight.w600)
                              const Text(
                                "It's your mind that needs convincing. Push past your limits, stay committed, and watch as your body transform into powerhouse of strength and resilience. Start your journey today & truly capable of!",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w600,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 30),
                              Row(
                                children: [
                                  ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryColor,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                    child: const Text('Get Started', style: TextStyle(fontWeight: FontWeight.bold)),
                                  ),
                                  const SizedBox(width: 16),
                                  OutlinedButton(
                                    onPressed: () {},
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: primaryColor,
                                      side: BorderSide(color: primaryColor, width: 2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                    child: const Text('Explore More', style: TextStyle(fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 30),
                              // Image size adjusted to prevent huge layout stretching
                              Center(
                                child: Image.asset(
                                  'assets/images/Theo Vance.jpg',
                                  height: 260, // Fixed reasonable height
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ADMIN DASHBOARD OVERVIEW SECTION
                        Container(
                          color: const Color(0xFFF8F9FA),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dashboard Overview',
                                style: GoogleFonts.balooThambi2(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              const SizedBox(height: 20),
                              GridView.count(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                children: [
                                  _buildStatCard(
                                    'Members',
                                    _dashboardData!['totalMembers'],
                                    Icons.people_alt,
                                    const Color(0xFF007bff),
                                    '/members',
                                  ),
                                  _buildStatCard(
                                    'Trainers',
                                    _dashboardData!['totalTrainers'],
                                    Icons.sports,
                                    const Color(0xFF6610f2),
                                    '/trainers',
                                  ),
                                  _buildStatCard(
                                    'Plans',
                                    _dashboardData!['totalPlans'],
                                    Icons.card_membership,
                                    const Color(0xFF28a745),
                                    '/plans',
                                  ),
                                  _buildStatCard(
                                    'Sessions',
                                    _dashboardData!['totalSessions'],
                                    Icons.event,
                                    const Color(0xFF20c997),
                                    '/sessions',
                                  ),
                                  _buildStatCard(
                                    'Memberships',
                                    _dashboardData!['activeMembers'],
                                    Icons.list_alt,
                                    const Color(0xFFe83e8c),
                                    '/memberships',
                                  ),
                                  _buildStatCard(
                                    'Attendance',
                                    'Track',
                                    Icons.analytics,
                                    const Color(0xFFfd7e14),
                                    '/attendance',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // BANNER SECTION
                        Container(
                          color: primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: const SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                Text(
                                  '  outdoor & online trainers   ⭐   personal training   ⭐   live classes   ⭐   personal trainers  ',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // ABOUT SECTION
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Fixed size and rounded corners for About image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.asset(
                                  'assets/images/about p1.jpg',
                                  height: 220,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Image.asset('assets/icons/dumbbell.jpg', width: 28, height: 28),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Body Transformation',
                                    style: TextStyle(
                                      color: primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              RichText(
                                text: TextSpan(
                                  style: Theme.of(context).textTheme.headlineMedium
                                      ?.copyWith(fontSize: 26, color: Colors.black87, fontWeight: FontWeight.bold),
                                  children: [
                                    const TextSpan(text: 'EMPOWERING YOU TO ACHIEVE\n'),
                                    TextSpan(
                                      text: 'YOUR FITNESS ',
                                      style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                                    ),
                                    const TextSpan(text: 'GOALS'),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Bolded text as requested
                              const Text(
                                "We believe fitness is more than just a workout—it's a lifestyle. With top-of-the-line facilities, certified trainers, and a supportive community, we are here to support you at every single step of your journey.",
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // WORKOUTS SECTION
                        Container(
                          color: Colors.black,
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'WORKOUTS',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Transform Your Body with Our Dynamic Upcoming Workouts',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _buildWorkoutCard(
                                'assets/images/workout 1.jpg',
                                'Full Body Workout',
                              ),
                              _buildWorkoutCard(
                                'assets/images/workout 2.jpg',
                                'Strength Training',
                              ),
                              _buildWorkoutCard(
                                'assets/images/workout 3.jpg',
                                'Cardio Session',
                              ),
                            ],
                          ),
                        ),

                        // WHY US SECTION
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Image.asset('assets/icons/dumbbell.jpg', width: 28, height: 28),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Why Us',
                                    style: TextStyle(
                                      color: primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              RichText(
                                text: TextSpan(
                                  style: Theme.of(context).textTheme.headlineMedium
                                      ?.copyWith(fontSize: 26, color: Colors.black87, fontWeight: FontWeight.bold),
                                  children: [
                                    const TextSpan(text: 'Elevate fitness with\n'),
                                    TextSpan(
                                      text: 'the best ',
                                      style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                                    ),
                                    const TextSpan(text: 'way possible'),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              _buildWhyUsFeature('01', 'personalized fitness plans'),
                              _buildWhyUsFeature('02', 'expert coaching'),
                              _buildWhyUsFeature('03', 'modern equipment'),
                            ],
                          ),
                        ),

                        // TDEE CALCULATOR SECTION (INTEGRATED ROUTE TO PREMIUM CALCULATOR)
                        Container(
                          margin: const EdgeInsets.all(20),
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0A0A2A), Color(0xFF1A1A4A)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                            border: Border.all(color: const Color(0xFF2D2D80)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2F5CFF).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(Icons.calculate, color: Color(0xFF5B6EFF), size: 32),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'TDEE & Fitness Calculator',
                                          style: GoogleFonts.rubik(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Track your metrics like a pro 💪',
                                          style: GoogleFonts.rubik(
                                            fontSize: 14,
                                            color: const Color(0xFFAAB0FF),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Calculate your BMR, BMI, Macronutrients, and Ideal Weight with our advanced premium calculator matching the website experience.',
                                style: GoogleFonts.rubik(
                                  color: const Color(0xFFDCDCFF),
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Container(
                                height: 50,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF2F5CFF), Color(0xFF6B3BFF)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pushNamed(context, '/calculator');
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    'Open Calculator ⚡',
                                    style: GoogleFonts.rubik(
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // FOOTER
                        Container(
                          color: const Color(0xFFF8F9FA),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Image.asset('assets/logos/logo.jpg', height: 45),
                              const SizedBox(height: 10),
                              const Text(
                                'Push harder, go further. Your fitness journey starts today!',
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'CONTACT US',
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              const Text('📞 +01094373104', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
                              const Text('✉️ menawilliam9417@gmail.com', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
                              const SizedBox(height: 20),
                              const Text(
                                'OUR GYM TIMING',
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                              const Text(
                                'Mon - Fri : 08:00 AM - 10:00 PM\nSat - Sun : 08:00 AM - 09:00 PM',
                                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87),
                              ),
                              const SizedBox(height: 20),
                              const Center(
                                child: Text(
                                  'Made by | Mena William',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildStatCard(
    String title,
    dynamic value,
    IconData icon,
    Color color,
    String routePath,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, routePath);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value?.toString() ?? '0',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[800],
                    fontWeight: FontWeight.bold, // Bolder label
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutCard(String imagePath, String title) {
    return Card(
      color: const Color(0xFF1E1E1E),
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.asset(imagePath, fit: BoxFit.cover, height: 180),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Discover',
                  style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhyUsFeature(String number, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'We tailor every workout to fit your unique goals.',
                  style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600), // Bolded
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(Color primaryColor) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFE9ECFF))),
            ),
            child: Center(
              child: Image.asset('assets/logos/logo.jpg', height: 80),
            ),
          ),
          _drawerItem(Icons.home, 'Home', true, () => Navigator.pop(context)),
          _drawerItem(Icons.people, 'Members', false, () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/members');
          }),
          _drawerItem(Icons.sports, 'Trainers', false, () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/trainers');
          }),
          _drawerItem(Icons.event, 'Sessions', false, () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/sessions');
          }),
          _drawerItem(Icons.card_membership, 'Plans', false, () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/plans');
          }),
          _drawerItem(Icons.list_alt, 'Memberships', false, () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/memberships');
          }),
          _drawerItem(Icons.analytics, 'Attendance', false, () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/attendance');
          }),
          _drawerItem(Icons.calculate, 'TDEE Calculator', false, () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/calculator');
          }),
        ],
      ),
    );
  }

  Widget _drawerItem(
    IconData icon,
    String title,
    bool isActive,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? Theme.of(context).primaryColor : Colors.grey[700],
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isActive ? Theme.of(context).primaryColor : Colors.grey[800],
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isActive,
      onTap: onTap,
    );
  }
}
