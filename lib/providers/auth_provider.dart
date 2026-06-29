import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  String? _token;
  String? _role;
  String? _email;
  String? _name;
  int? _memberId;

  bool get isAuthenticated => _token != null;
  String? get role => _role;
  String? get email => _email;
  String? get name => _name;
  int? get memberId => _memberId;

  /// Restore session on app start
  Future<void> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    _role = prefs.getString('role');
    _email = prefs.getString('email');
    _name = prefs.getString('name');
    _memberId = prefs.getInt('memberId');
    notifyListeners();
  }

  /// Unified login — works for ALL roles (SuperAdmin, Admin, Trainer, Member)
  Future<bool> login(String email, String password) async {
    try {
      final data = await _apiService.login(email, password);
      _token = data['token']; 
      _role = data['role'];
      _email = data['email'];
      _name = data['name'];
      _memberId = data['memberId'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
      await prefs.setString('role', _role!);
      await prefs.setString('email', _email ?? '');
      await prefs.setString('name', _name ?? '');
      if (_memberId != null) {
        await prefs.setInt('memberId', _memberId!);
      } else {
        await prefs.remove('memberId');
      }

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _role = null;
    _email = null;
    _name = null;
    _memberId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
