import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Use 10.0.2.2 for Android Emulator, or localhost for Windows/Web.
  // Make sure the port matches your ASP.NET API port (e.g., 5076)
  static String get baseUrl {
    try {
      if (!kIsWeb && Platform.isAndroid) {
        return 'http://10.0.2.2:5076/api';
      }
    } catch (_) {}
    return 'http://localhost:5076/api';
  }

  static String getImageUrl(String? fileName, String folder) {
    if (fileName == null || fileName.isEmpty) return '';
    if (fileName.startsWith('http')) return fileName;
    final base = baseUrl.replaceAll('/api', '');
    return '$base/images/$folder/$fileName';
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Unified login — works for Admin, SuperAdmin, Trainer, Member
  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/Auth/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Login failed: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> getDashboardData() async {
    final url = Uri.parse('$baseUrl/Dashboard');
    final response = await http.get(url, headers: await getHeaders());
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load dashboard data: ${response.body}');
    }
  }

  Future<List<dynamic>> getMembers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/Members'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load members');
  }

  Future<List<dynamic>> getTrainers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/Trainers'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load trainers');
  }

  Future<List<dynamic>> getSessions() async {
    final response = await http.get(
      Uri.parse('$baseUrl/Sessions'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load sessions');
  }

  Future<List<dynamic>> getPlans() async {
    final response = await http.get(
      Uri.parse('$baseUrl/Plans'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load plans');
  }

  Future<List<dynamic>> getMemberships() async {
    final response = await http.get(
      Uri.parse('$baseUrl/Memberships'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load memberships');
  }

  // ---- POST METHODS (CREATE) ----

  Future<void> createMember(Map<String, dynamic> data, String? photoPath) async {
    final url = Uri.parse('$baseUrl/Members');
    final request = http.MultipartRequest('POST', url);

    // Get authorization headers and merge them
    final headers = await getHeaders();
    headers.remove('Content-Type'); // http client sets this with boundary
    request.headers.addAll(headers);

    // Add string fields
    data.forEach((key, value) {
      if (value != null) {
        request.fields[key] = value.toString();
      }
    });

    // Upload the photo
    if (photoPath != null && photoPath.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath('Photo', photoPath));
    }

    final streamedResponse = await request.send().timeout(const Duration(seconds: 15));
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add member: ${response.body}');
    }
  }

  Future<void> createTrainer(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/Trainers'),
      headers: await getHeaders(),
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add trainer: ${response.body}');
    }
  }

  Future<void> createPlan(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/Plans'),
      headers: await getHeaders(),
      body: jsonEncode(data),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add plan: ${response.body}');
    }
  }

  Future<void> createSession(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/Sessions'),
      headers: await getHeaders(),
      body: jsonEncode(data),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add session: ${response.body}');
    }
  }

  Future<List<dynamic>> getSessionTrainers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/Sessions/dropdowns/trainers'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load session trainers');
  }

  Future<List<dynamic>> getSessionCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/Sessions/dropdowns/categories'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load session categories');
  }

  Future<List<dynamic>> getAttendanceDashboard() async {
    final response = await http.get(
      Uri.parse('$baseUrl/Members/attendance-dashboard'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load attendance dashboard: ${response.body}');
  }

  Future<Map<String, dynamic>> getMember(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/Members/$id'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load member details');
  }

  Future<Map<String, dynamic>> getMemberHealth(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/Members/$id/health'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load member health details');
  }

  Future<Map<String, dynamic>> getTrainer(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/Trainers/$id'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load trainer details');
  }

  Future<Map<String, dynamic>> getSession(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/Sessions/$id'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load session details');
  }

  // ---- DELETE METHODS ----
  Future<void> deleteMember(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/Members/$id'),
      headers: await getHeaders(),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete member: ${response.body}');
    }
  }

  Future<void> deleteTrainer(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/Trainers/$id'),
      headers: await getHeaders(),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete trainer: ${response.body}');
    }
  }

  Future<void> deleteSession(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/Sessions/$id'),
      headers: await getHeaders(),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete session: ${response.body}');
    }
  }

  // ---- UPDATE METHODS ----
  Future<bool> assignMembership(int memberId, int planId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/Memberships/assign'),
      headers: await getHeaders(),
      body: jsonEncode({
        'memberId': memberId,
        'planId': planId,
      }),
    );
    return response.statusCode == 200;
  }

  Future<bool> bookSession(int sessionId, int memberId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/Sessions/$sessionId/book/$memberId'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to book session: ${response.body}');
    }
  }

  Future<void> updateMember(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/Members/$id'),
      headers: await getHeaders(),
      body: jsonEncode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update member: ${response.body}');
    }
  }

  Future<void> updateTrainer(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/Trainers/$id'),
      headers: await getHeaders(),
      body: jsonEncode(data),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Failed to update trainer: ${response.body}');
    }
  }

  Future<void> updateSession(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/Sessions/$id'),
      headers: await getHeaders(),
      body: jsonEncode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update session: ${response.body}');
    }
  }

  Future<void> updatePlan(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl/Plans/$id'),
      headers: await getHeaders(),
      body: jsonEncode(data),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update plan: ${response.body}');
    }
  }

  Future<void> togglePlanStatus(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/Plans/$id/toggle-status'),
      headers: await getHeaders(),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to toggle plan status: ${response.body}');
    }
  }

  // ─────────────────────────────────────────────
  // MEMBER DASHBOARD
  // ─────────────────────────────────────────────

  Future<Map<String, dynamic>> getMemberDashboardMe() async {
    final response = await http.get(
      Uri.parse('$baseUrl/MemberDashboard/me'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load member profile: ${response.body}');
  }

  Future<Map<String, dynamic>> getMemberDashboardMembership() async {
    final response = await http.get(
      Uri.parse('$baseUrl/MemberDashboard/membership'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load membership: ${response.body}');
  }

  Future<List<dynamic>> getMemberDashboardSessions() async {
    final response = await http.get(
      Uri.parse('$baseUrl/MemberDashboard/sessions'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load sessions: ${response.body}');
  }

  Future<Map<String, dynamic>> getMemberDashboardBodyStats() async {
    final response = await http.get(
      Uri.parse('$baseUrl/MemberDashboard/body-stats'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load body stats: ${response.body}');
  }
  Future<void> addMemberBodyStat(double weight, double? bodyFat) async {
    final response = await http.post(
      Uri.parse('$baseUrl/MemberDashboard/body-stats'),
      headers: await getHeaders(),
      body: jsonEncode({
        'weight': weight,
        'bodyFatPercentage': bodyFat,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to add body stat: ${response.body}');
    }
  }

  // ─────────────────────────────────────────────
  // TRAINER DASHBOARD
  // ─────────────────────────────────────────────

  Future<Map<String, dynamic>> getTrainerDashboardMe() async {
    final response = await http.get(
      Uri.parse('$baseUrl/TrainerDashboard/me'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load trainer profile: ${response.body}');
  }

  Future<List<dynamic>> getTrainerDashboardSessions() async {
    final response = await http.get(
      Uri.parse('$baseUrl/TrainerDashboard/sessions'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load trainer sessions: ${response.body}');
  }

  Future<List<dynamic>> getTrainerSessionMembers(int sessionId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/TrainerDashboard/sessions/$sessionId/members'),
      headers: await getHeaders(),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to load session members: ${response.body}');
  }

  Future<void> markAttendance(int sessionId, int memberId, bool isAttended) async {
    final response = await http.post(
      Uri.parse('$baseUrl/TrainerDashboard/sessions/$sessionId/attendance'),
      headers: await getHeaders(),
      body: jsonEncode({'memberId': memberId, 'isAttended': isAttended}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to mark attendance: ${response.body}');
    }
  }

  Future<void> checkIn(int sessionId, int memberId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/TrainerDashboard/sessions/$sessionId/checkin'),
      headers: await getHeaders(),
      body: jsonEncode({'memberId': memberId}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to check in: ${response.body}');
    }
  }

  Future<void> checkOut(int sessionId, int memberId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/TrainerDashboard/sessions/$sessionId/checkout'),
      headers: await getHeaders(),
      body: jsonEncode({'memberId': memberId}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to check out: ${response.body}');
    }
  }

  // ─────────────────────────────────────────────
  // CALORIE CALCULATOR
  // ─────────────────────────────────────────────

  Future<void> saveCalorieCalculation(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/CalorieCalculator/calculate-and-save'),
      headers: await getHeaders(),
      body: jsonEncode(data),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to save calculation: ${response.body}');
    }
  }
}
