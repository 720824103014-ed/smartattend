import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Android emulator uses 10.0.2.2 to access the computer hosting FastAPI.
  // For a physical phone, replace this with your computer's LAN IPv4 address.
  static const String baseUrl = 'http://172.20.10.2:8000';

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _tokenKey = 'access_token';

  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Accept': 'application/json',
      },
      body: {'username': username, 'password': password},
    );

    if (response.statusCode != 200) {
      throw Exception('Login failed: check your username and password.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final token = data['access_token'] as String?;

    if (token == null || token.isEmpty) {
      throw Exception('The server did not return an access token.');
    }

    await _storage.write(key: _tokenKey, value: token);

    return await getCurrentUser();
  }

  static Future<Map<String, dynamic>> getCurrentUser() async {
    final token = await _storage.read(key: _tokenKey);

    if (token == null || token.isEmpty) {
      throw Exception('You are not logged in.');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 401) {
      await logout();
      throw Exception('Your session expired. Please log in again.');
    }

    if (response.statusCode != 200) {
      throw Exception('Could not retrieve your account details.');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
  }
}
