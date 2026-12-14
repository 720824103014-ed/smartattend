import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'api_service.dart';

class RoomAttendanceApiService {
  static Future<Map<String, String>> _headers({bool jsonBody = true}) async {
    final token = await ApiService.getSavedToken();
    return {
      if (jsonBody) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static dynamic _handleResponse(http.Response res, String action) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.body.isEmpty) return {};
      return jsonDecode(res.body);
    }
    String detail = 'HTTP ${res.statusCode}';
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map && decoded['detail'] != null) {
        detail = decoded['detail'].toString();
      }
    } catch (_) {}
    throw Exception('$action failed: $detail');
  }

  static Future<List<Map<String, dynamic>>> getCampuses() async {
    final res = await http
        .get(Uri.parse('${ApiService.baseUrl}/api/room-attendance/campuses'), headers: await _headers(jsonBody: false))
        .timeout(const Duration(seconds: 12));
    return List<Map<String, dynamic>>.from(_handleResponse(res, 'Load campuses') as List);
  }

  static Future<List<Map<String, dynamic>>> getHostels({int? campusId}) async {
    final uri = Uri.parse('${ApiService.baseUrl}/api/room-attendance/hostels').replace(
      queryParameters: campusId != null ? {'campus_id': '$campusId'} : null,
    );
    final res = await http.get(uri, headers: await _headers(jsonBody: false)).timeout(const Duration(seconds: 12));
    return List<Map<String, dynamic>>.from(_handleResponse(res, 'Load hostels') as List);
  }

  static Future<List<Map<String, dynamic>>> getFloors(int hostelId, {String? sessionDate}) async {
    final uri = Uri.parse('${ApiService.baseUrl}/api/room-attendance/hostels/$hostelId/floors').replace(
      queryParameters: sessionDate != null ? {'session_date': sessionDate} : null,
    );
    final res = await http.get(uri, headers: await _headers(jsonBody: false)).timeout(const Duration(seconds: 12));
    return List<Map<String, dynamic>>.from(_handleResponse(res, 'Load floors') as List);
  }

  static Future<List<Map<String, dynamic>>> getRooms(int floorId, {String? sessionDate}) async {
    final uri = Uri.parse('${ApiService.baseUrl}/api/room-attendance/floors/$floorId/rooms').replace(
      queryParameters: sessionDate != null ? {'session_date': sessionDate} : null,
    );
    final res = await http.get(uri, headers: await _headers(jsonBody: false)).timeout(const Duration(seconds: 12));
    return List<Map<String, dynamic>>.from(_handleResponse(res, 'Load rooms') as List);
  }

  static Future<List<Map<String, dynamic>>> getRoomStudents(int roomId, {String? sessionDate}) async {
    final uri = Uri.parse('${ApiService.baseUrl}/api/room-attendance/rooms/$roomId/students').replace(
      queryParameters: sessionDate != null ? {'session_date': sessionDate} : null,
    );
    final res = await http.get(uri, headers: await _headers(jsonBody: false)).timeout(const Duration(seconds: 12));
    return List<Map<String, dynamic>>.from(_handleResponse(res, 'Load room students') as List);
  }

  static Future<Map<String, dynamic>> startSession({
    required int roomId,
    String sessionType = 'Night',
  }) async {
    final res = await http
        .post(
          Uri.parse('${ApiService.baseUrl}/api/room-attendance/sessions'),
          headers: await _headers(),
          body: jsonEncode({'room_id': roomId, 'session_type': sessionType}),
        )
        .timeout(const Duration(seconds: 12));
    return Map<String, dynamic>.from(_handleResponse(res, 'Start room session') as Map);
  }

  static Future<Map<String, dynamic>> getSession(int sessionId) async {
    final res = await http
        .get(Uri.parse('${ApiService.baseUrl}/api/room-attendance/sessions/$sessionId'), headers: await _headers(jsonBody: false))
        .timeout(const Duration(seconds: 12));
    return Map<String, dynamic>.from(_handleResponse(res, 'Get session summary') as Map);
  }

  static Future<Map<String, dynamic>> verifyStudent({
    required int sessionId,
    required String eventUuid,
    String? studentUuid,
    String verificationMethod = 'Face Recognition',
    double? matchScore,
    String? deviceId,
    DateTime? verifiedAt,
  }) async {
    final res = await http
        .post(
          Uri.parse('${ApiService.baseUrl}/api/room-attendance/sessions/$sessionId/verify'),
          headers: await _headers(),
          body: jsonEncode({
            'event_uuid': eventUuid,
            'student_uuid': studentUuid,
            'verification_method': verificationMethod,
            'match_score': matchScore,
            'device_id': deviceId,
            if (verifiedAt != null) 'verified_at': verifiedAt.toUtc().toIso8601String(),
          }),
        )
        .timeout(const Duration(seconds: 12));
    return Map<String, dynamic>.from(_handleResponse(res, 'Verify room student') as Map);
  }

  static Future<Map<String, dynamic>> finalizeSession(int sessionId) async {
    final res = await http
        .post(
          Uri.parse('${ApiService.baseUrl}/api/room-attendance/sessions/$sessionId/finalize'),
          headers: await _headers(jsonBody: false),
        )
        .timeout(const Duration(seconds: 12));
    return Map<String, dynamic>.from(_handleResponse(res, 'Finalize room session') as Map);
  }

  static Future<Map<String, dynamic>> syncOfflineEvents(List<Map<String, dynamic>> events) async {
    final res = await http
        .post(
          Uri.parse('${ApiService.baseUrl}/api/room-attendance/sync'),
          headers: await _headers(),
          body: jsonEncode({'events': events}),
        )
        .timeout(const Duration(seconds: 20));
    return Map<String, dynamic>.from(_handleResponse(res, 'Sync room events') as Map);
  }

  static Future<Map<String, dynamic>> getDashboard({int? hostelId, String? sessionDate}) async {
    final qp = <String, String>{};
    if (hostelId != null) qp['hostel_id'] = '$hostelId';
    if (sessionDate != null) qp['session_date'] = sessionDate;
    final uri = Uri.parse('${ApiService.baseUrl}/api/room-attendance/dashboard').replace(
      queryParameters: qp.isEmpty ? null : qp,
    );
    final res = await http.get(uri, headers: await _headers(jsonBody: false)).timeout(const Duration(seconds: 12));
    return Map<String, dynamic>.from(_handleResponse(res, 'Load room dashboard') as Map);
  }

  static Future<List<Map<String, dynamic>>> getMismatches({String? alertStatus, int? hostelId}) async {
    final qp = <String, String>{};
    if (alertStatus != null) qp['alert_status'] = alertStatus;
    if (hostelId != null) qp['hostel_id'] = '$hostelId';
    final uri = Uri.parse('${ApiService.baseUrl}/api/room-attendance/mismatches').replace(
      queryParameters: qp.isEmpty ? null : qp,
    );
    final res = await http.get(uri, headers: await _headers(jsonBody: false)).timeout(const Duration(seconds: 12));
    return List<Map<String, dynamic>>.from(_handleResponse(res, 'Load mismatches') as List);
  }

  static Future<Map<String, dynamic>> resolveMismatch({
    required int alertId,
    required String alertStatus,
    String? resolutionNotes,
  }) async {
    final res = await http
        .post(
          Uri.parse('${ApiService.baseUrl}/api/room-attendance/mismatches/$alertId/resolve'),
          headers: await _headers(),
          body: jsonEncode({
            'alert_status': alertStatus,
            'resolution_notes': resolutionNotes,
          }),
        )
        .timeout(const Duration(seconds: 12));
    return Map<String, dynamic>.from(_handleResponse(res, 'Resolve mismatch') as Map);
  }

  static Future<Map<String, dynamic>> seedC2() async {
    final res = await http
        .post(
          Uri.parse('${ApiService.baseUrl}/api/room-attendance/admin/seed-c2'),
          headers: await _headers(jsonBody: false),
        )
        .timeout(const Duration(seconds: 20));
    return Map<String, dynamic>.from(_handleResponse(res, 'Seed C2 structure') as Map);
  }

  static Future<List<Map<String, dynamic>>> getReports({String? sessionDate, int? hostelId}) async {
    final qp = <String, String>{};
    if (sessionDate != null) qp['session_date'] = sessionDate;
    if (hostelId != null) qp['hostel_id'] = '$hostelId';
    final uri = Uri.parse('${ApiService.baseUrl}/api/room-attendance/reports').replace(
      queryParameters: qp.isEmpty ? null : qp,
    );
    final res = await http.get(uri, headers: await _headers(jsonBody: false)).timeout(const Duration(seconds: 12));
    return List<Map<String, dynamic>>.from(_handleResponse(res, 'Load room reports') as List);
  }

  static Future<Uint8List> downloadExcel({String? sessionDate, int? hostelId}) async {
    final qp = <String, String>{};
    if (sessionDate != null) qp['session_date'] = sessionDate;
    if (hostelId != null) qp['hostel_id'] = '$hostelId';
    final uri = Uri.parse('${ApiService.baseUrl}/api/room-attendance/exports/excel').replace(
      queryParameters: qp.isEmpty ? null : qp,
    );
    final res = await http.get(uri, headers: await _headers(jsonBody: false)).timeout(const Duration(seconds: 25));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return res.bodyBytes;
    }
    throw Exception('Excel export failed: HTTP ${res.statusCode}');
  }
}
