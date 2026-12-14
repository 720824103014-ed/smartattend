import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // API configuration for Windows and Android.
  // Update this IP if your PC's Wi-Fi IPv4 address changes.
  static const String _pcWifiIp = '172.20.10.2';

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    if (Platform.isAndroid) {
      // Physical Samsung phone connects to the PC over Wi-Fi.
      return 'http://$_pcWifiIp:8000';
    }

    // Windows desktop application.
    return 'http://127.0.0.1:8000';
  }

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'access_token';
  static const Duration _timeout = Duration(seconds: 15);

  static const Set<String> validMeals = {
    'Breakfast',
    'Lunch',
    'Snacks',
    'Dinner',
  };

  // --------------------------------------------------
  // LOGIN
  // --------------------------------------------------

  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/login'),
            headers: {
              'Content-Type': 'application/x-www-form-urlencoded',
              'Accept': 'application/json',
            },
            body: {'username': username, 'password': password},
          )
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw Exception(
          _errorMessage(response, 'Login failed. Check your credentials.'),
        );
      }

      final data = _decodeMap(response);
      final token = data['access_token'] as String?;

      if (token == null || token.isEmpty) {
        throw Exception('The server did not return an access token.');
      }

      await _storage.write(key: _tokenKey, value: token);

      return await getCurrentUser();
    } on TimeoutException {
      throw Exception('Login timed out. Check your network and try again.');
    } on http.ClientException {
      throw Exception(
        'Cannot connect to the server. Check the server address and Wi-Fi.',
      );
    }
  }

  // --------------------------------------------------
  // GET CURRENT LOGGED-IN USER
  // --------------------------------------------------

  static Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _authorizedRequest(
      method: 'GET',
      endpoint: '/auth/me',
    );

    return _decodeMap(response);
  }

  // --------------------------------------------------
  // DASHBOARD SUMMARY
  // --------------------------------------------------

  static Future<Map<String, dynamic>> getDashboardSummary({
    required String role,
  }) async {
    final normalizedRole = role.trim().toLowerCase();

    final String endpoint;

    switch (normalizedRole) {
      case 'admin':
        endpoint = '/admin/summary';
        break;
      case 'warden':
        endpoint = '/warden/summary';
        break;
      default:
        throw Exception('Unsupported account role: $role');
    }

    final response = await _authorizedRequest(
      method: 'GET',
      endpoint: endpoint,
    );

    return _decodeMap(response);
  }

  // --------------------------------------------------
  // REGISTER STUDENT
  // --------------------------------------------------

  static Future<Map<String, dynamic>> createStudent({
    required String studentUuid,
    required String name,
    required String rollNumber,
    required int hostelId,
    String? college,
    String? department,
    int? year,
  }) async {
    final body = <String, dynamic>{
      'student_uuid': studentUuid,
      'name': name.trim(),
      'roll_number': rollNumber.trim(),
      'hostel_id': hostelId,
      if (college != null) 'college': college,
      if (department != null) 'department': department,
      if (year != null) 'year': year,
    };

    final response = await _authorizedRequest(
      method: 'POST',
      endpoint: '/admin/students',
      body: body,
    );

    return _decodeMap(response);
  }

  // --------------------------------------------------
  // LIST STUDENTS
  // --------------------------------------------------

  static Future<List<Map<String, dynamic>>> getStudents() async {
    final response = await _authorizedRequest(
      method: 'GET',
      endpoint: '/admin/students',
    );

    return _decodeList(response, 'student list');
  }

  // --------------------------------------------------
  // RECORD MEAL ATTENDANCE
  // --------------------------------------------------

  static Future<Map<String, dynamic>> recordAttendance({
    required String studentUuid,
    required String meal,
    required String date,
    String verificationMethod = 'Manual',
    double? matchScore,
  }) async {
    if (!validMeals.contains(meal)) {
      throw Exception(
        'Invalid meal. Choose Breakfast, Lunch, Snacks, or Dinner.',
      );
    }

    final body = <String, dynamic>{
      'student_uuid': studentUuid,
      'meal': meal,
      'date': date,
      'verification_method': verificationMethod,
      'match_score': matchScore,
    };

    final response = await _authorizedRequest(
      method: 'POST',
      endpoint: '/attendance',
      body: body,
    );

    return _decodeMap(response);
  }

  // --------------------------------------------------
  // LIST ATTENDANCE
  // --------------------------------------------------

  static Future<List<Map<String, dynamic>>> getAttendance({
    String? attendanceDate,
    String? meal,
  }) async {
    if (meal != null && meal.isNotEmpty && !validMeals.contains(meal)) {
      throw Exception(
        'Invalid meal. Choose Breakfast, Lunch, Snacks, or Dinner.',
      );
    }

    final queryParameters = <String, String>{};

    if (attendanceDate != null && attendanceDate.isNotEmpty) {
      queryParameters['attendance_date'] = attendanceDate;
    }

    if (meal != null && meal.isNotEmpty) {
      queryParameters['meal'] = meal;
    }

    final uri = Uri.parse('$baseUrl/attendance').replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );

    final response = await _authorizedRequest(method: 'GET', uri: uri);

    return _decodeList(response, 'attendance list');
  }

  // --------------------------------------------------
  // ATTENDANCE REPORTS
  // --------------------------------------------------

  static Future<Map<String, dynamic>> getDailyReport(DateTime date) async {
    final day =
        '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';

    final response = await _authorizedRequest(
      method: 'GET',
      endpoint: '/admin/reports/daily?report_date=$day',
    );

    return _decodeMap(response);
  }

  static Future<Map<String, dynamic>> getMonthlyReport(
    int year,
    int month,
  ) async {
    final response = await _authorizedRequest(
      method: 'GET',
      endpoint: '/admin/reports/monthly?year=$year&month=$month',
    );

    return _decodeMap(response);
  }

  static Future<Map<String, dynamic>> getYearlyReport(int year) async {
    final response = await _authorizedRequest(
      method: 'GET',
      endpoint: '/admin/reports/yearly?year=$year',
    );

    return _decodeMap(response);
  }

  // --------------------------------------------------
  // COMMON AUTHENTICATED HTTP REQUEST
  // --------------------------------------------------

  static Future<http.Response> _authorizedRequest({
    required String method,
    String? endpoint,
    Uri? uri,
    Map<String, dynamic>? body,
  }) async {
    final token = await _storage.read(key: _tokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('Please log in first.');
    }

    if (uri == null && endpoint == null) {
      throw ArgumentError('Provide either endpoint or uri.');
    }

    final requestUri = uri ?? Uri.parse('$baseUrl$endpoint');

    final headers = <String, String>{
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      if (method == 'POST') 'Content-Type': 'application/json',
    };

    try {
      late final http.Response response;

      switch (method) {
        case 'GET':
          response = await http
              .get(requestUri, headers: headers)
              .timeout(_timeout);
          break;

        case 'POST':
          response = await http
              .post(
                requestUri,
                headers: headers,
                body: jsonEncode(body ?? <String, dynamic>{}),
              )
              .timeout(_timeout);
          break;

        default:
          throw ArgumentError('Unsupported HTTP method: $method');
      }

      if (response.statusCode == 401) {
        await logout();
        throw Exception('Your session expired. Please log in again.');
      }

      if (response.statusCode == 403) {
        throw Exception(
          _errorMessage(response, 'You do not have permission to do this.'),
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(_errorMessage(response, 'Request failed.'));
      }

      return response;
    } on TimeoutException {
      throw Exception('The server took too long to respond. Try again.');
    } on http.ClientException {
      throw Exception(
        'Cannot connect to the server. Check the PC IP address, '
        'Wi-Fi connection, and backend status.',
      );
    }
  }

  // --------------------------------------------------
  // RESPONSE HELPERS
  // --------------------------------------------------

  static Map<String, dynamic> _decodeMap(http.Response response) {
    final dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw Exception('The server returned invalid JSON.');
    }

    if (decoded is! Map) {
      throw Exception('The server returned an invalid object.');
    }

    return Map<String, dynamic>.from(decoded);
  }

  static List<Map<String, dynamic>> _decodeList(
    http.Response response,
    String description,
  ) {
    final dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw Exception('The server returned invalid JSON.');
    }

    if (decoded is! List) {
      throw Exception('The server returned an invalid $description.');
    }

    return decoded.map((item) {
      if (item is! Map) {
        throw Exception('The server returned an invalid record.');
      }

      return Map<String, dynamic>.from(item);
    }).toList();
  }

  static String _errorMessage(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map && decoded['detail'] != null) {
        return '${decoded['detail']} '
            '(HTTP ${response.statusCode})';
      }
    } catch (_) {
      // Use the fallback when the response is not JSON.
    }

    return '$fallback (HTTP ${response.statusCode})';
  }

  // --------------------------------------------------
  // LOGOUT
  // --------------------------------------------------

  static Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
  }
}
