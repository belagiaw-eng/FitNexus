import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/member_dashboard_screen.dart';
import 'screens/trainer_dashboard_screen.dart';
import 'screens/members_screen.dart';
import 'screens/trainers_screen.dart';
import 'screens/sessions_screen.dart';
import 'screens/plans_screen.dart';
import 'screens/memberships_screen.dart';
import 'screens/attendance_dashboard_screen.dart';
import 'screens/calculator_screen.dart';

import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  final authProvider = AuthProvider();
  await authProvider.checkAuthStatus();

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider.value(value: authProvider)],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// Returns the initial screen based on authentication state and role.
  Widget _resolveHome(AuthProvider auth) {
    if (!auth.isAuthenticated) return const LoginScreen();
    switch (auth.role) {
      case 'Member':  return const MemberDashboardScreen();
      case 'Trainer': return const TrainerDashboardScreen();
      default:        return const DashboardScreen(); // Admin / SuperAdmin
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor      = Color(0xFF070093);
    const blackAlternative  = Color(0xFF242424);

    return MaterialApp(
      title: 'Power Fitness',
      theme: ThemeData(
        primaryColor: primaryColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: blackAlternative,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        textTheme: GoogleFonts.rubikTextTheme(Theme.of(context).textTheme)
            .copyWith(
              displayLarge:  GoogleFonts.balooThambi2(color: primaryColor, fontWeight: FontWeight.bold),
              displayMedium: GoogleFonts.balooThambi2(color: primaryColor, fontWeight: FontWeight.bold),
              displaySmall:  GoogleFonts.balooThambi2(color: primaryColor, fontWeight: FontWeight.bold),
              headlineLarge: GoogleFonts.balooThambi2(color: primaryColor, fontWeight: FontWeight.bold),
              headlineMedium:GoogleFonts.balooThambi2(color: primaryColor, fontWeight: FontWeight.bold),
              titleLarge:    GoogleFonts.balooThambi2(color: primaryColor, fontWeight: FontWeight.bold),
            ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: primaryColor,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.balooThambi2(color: primaryColor, fontSize: 24, fontWeight: FontWeight.bold),
          iconTheme: const IconThemeData(color: primaryColor),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
        useMaterial3: true,
      ),
      // Dynamic home — resolved from auth state + role
      home: Consumer<AuthProvider>(
        builder: (ctx, auth, child) => _resolveHome(auth),
      ),
      routes: {
        '/login':              (ctx) => const LoginScreen(),
        '/dashboard':          (ctx) => const DashboardScreen(),
        '/member-dashboard':   (ctx) => const MemberDashboardScreen(),
        '/trainer-dashboard':  (ctx) => const TrainerDashboardScreen(),
        '/members':            (ctx) => const MembersScreen(),
        '/trainers':           (ctx) => const TrainersScreen(),
        '/sessions':           (ctx) => const SessionsScreen(),
        '/plans':              (ctx) => const PlansScreen(),
        '/memberships':        (ctx) => const MembershipsScreen(),
        '/attendance':         (ctx) => const AttendanceDashboardScreen(),
        '/calculator':         (ctx) => const CalculatorScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
