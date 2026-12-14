import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import 'api_service.dart';

class CachedStudentFace {
  final String studentUuid;
  final String name;
  final String rollNumber;
  final String campusCode;
  final String hostelCode;
  final String roomNumber;
  final String department;
  final String academicYear;
  final int year;
  final bool isActive;
  final List<double>? embedding;
  final List<List<double>> arcfaceEmbeddings;
  final List<double>? legacyEmbedding;

  const CachedStudentFace({
    required this.studentUuid,
    required this.name,
    required this.rollNumber,
    required this.campusCode,
    required this.hostelCode,
    required this.roomNumber,
    required this.department,
    required this.academicYear,
    required this.year,
    required this.isActive,
    required this.embedding,
    this.arcfaceEmbeddings = const [],
    this.legacyEmbedding,
  });

  bool get hasArcFace => arcfaceEmbeddings.isNotEmpty;

  Map<String, dynamic> toMap() => {
        'student_uuid': studentUuid,
        'id': studentUuid,
        'name': name,
        'rollNo': rollNumber,
        'roll_number': rollNumber,
        'campus_code': campusCode,
        'college': campusCode,
        'hostel_code': hostelCode,
        'room_number': roomNumber,
        'department': department,
        'academic_year': academicYear,
        'year': year.toString(),
        'is_active': isActive,
        'embedding': embedding,
        'arcface_embeddings': arcfaceEmbeddings,
        'legacy_embedding': legacyEmbedding,
      };
}

class SyncService {
  static final SyncService instance = SyncService._internal();
  SyncService._internal();

  final AppDatabase _db = AppDatabase();
  Timer? _autoSyncTimer;
  bool _isSyncing = false;
  List<CachedStudentFace> _memoryFaceCache = [];

  List<CachedStudentFace> get cachedFaces => _memoryFaceCache;

  void initialize() {
    // Load SQLite face cache immediately for instant offline recognition
    loadFaceCacheFromSqlite();

    // Auto-sync unsynced SQLite meal logs every 15 seconds
    _autoSyncTimer?.cancel();
    _autoSyncTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      flushOfflineAttendance();
    });
  }

  void dispose() {
    _autoSyncTimer?.cancel();
    _db.close();
  }

  // -----------------------------------------------------------------------
  // SQLITE IN-MEMORY CACHE FOR FAST FACE RETRIEVAL
  // -----------------------------------------------------------------------
  Future<List<CachedStudentFace>> loadFaceCacheFromSqlite() async {
    try {
      final rows = await _db.getAllStudents();
      final list = <CachedStudentFace>[];
      for (final s in rows) {
        List<double>? emb;
        final arcfaceList = <List<double>>[];
        List<double>? legacyEmb;
        if (s.embedding != null && s.embedding!.isNotEmpty) {
          try {
            final decoded = jsonDecode(s.embedding!);
            if (decoded is Map) {
              final rawArc = decoded['arcface'];
              if (rawArc is List) {
                for (final item in rawArc) {
                  if (item is List && item.isNotEmpty) {
                    arcfaceList.add(item.map((e) => (e as num).toDouble()).toList());
                  }
                }
              }
              final rawLegacy = decoded['legacy'];
              if (rawLegacy is List && rawLegacy.isNotEmpty) {
                legacyEmb = rawLegacy.map((e) => (e as num).toDouble()).toList();
              }
              emb = arcfaceList.isNotEmpty ? arcfaceList.first : legacyEmb;
            } else if (decoded is List) {
              final vec = decoded.map((e) => (e as num).toDouble()).toList();
              emb = vec;
              if (vec.length == 128) {
                arcfaceList.add(vec);
              } else {
                legacyEmb = vec;
              }
            }
          } catch (_) {}
        }
        list.add(
          CachedStudentFace(
            studentUuid: s.studentUuid,
            name: s.name,
            rollNumber: s.rollNumber,
            campusCode: s.college ?? 'HIT',
            hostelCode: s.hostelCode ?? '',
            roomNumber: s.roomNumber ?? '',
            department: s.department ?? '',
            academicYear: s.academicYear ?? 'Year ${s.year ?? 1}',
            year: s.year ?? 1,
            isActive: s.isActive,
            embedding: emb,
            arcfaceEmbeddings: arcfaceList,
            legacyEmbedding: legacyEmb,
          ),
        );
      }
      _memoryFaceCache = list;
      return list;
    } catch (e) {
      debugPrint('SQLITE CACHE LOAD ERROR: $e');
      return _memoryFaceCache;
    }
  }

  // -----------------------------------------------------------------------
  // DOWNLOAD: Single-Trip Delta/Full Sync -> SQLite
  // -----------------------------------------------------------------------
  static String? _mergeEmbeddingJson({
    String? existingJson,
    required List<List<double>> newArcFace,
    required List<double>? newLegacy,
  }) {
    if (newArcFace.isEmpty && newLegacy == null) {
      return existingJson;
    }

    List<dynamic> mergedArc = newArcFace;
    List<dynamic>? mergedLegacy = newLegacy;

    if (existingJson != null && existingJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(existingJson);
        if (decoded is Map) {
          if (newArcFace.isEmpty && decoded['arcface'] is List) {
            mergedArc = List<dynamic>.from(decoded['arcface'] as List);
          }
          if (newLegacy == null && decoded['legacy'] is List) {
            mergedLegacy = List<dynamic>.from(decoded['legacy'] as List);
          }
        } else if (decoded is List) {
          if (newLegacy == null && decoded.length != 128) {
            mergedLegacy = decoded;
          } else if (newArcFace.isEmpty && decoded.length == 128) {
            mergedArc = [decoded];
          }
        }
      } catch (_) {}
    }

    return jsonEncode({
      'arcface': mergedArc,
      if (mergedLegacy != null) 'legacy': mergedLegacy,
    });
  }

  Future<Map<String, int>> syncDownStudentsAndTemplates({
    bool fullSync = false,
  }) async {
    try {
      final metaBox = Hive.isBoxOpen('sync_meta')
          ? Hive.box('sync_meta')
          : await Hive.openBox('sync_meta');
      final lastSyncRaw = metaBox.get('last_students_sync')?.toString();
      final lastSyncTime =
          lastSyncRaw != null ? DateTime.tryParse(lastSyncRaw) : null;
      final existingStudents = await _db.getAllStudents();

      final bool runFullSync =
          fullSync || lastSyncTime == null || existingStudents.isEmpty;

      final bundle = await ApiService.syncBundle(
        since: runFullSync ? null : lastSyncTime,
      );

      final rawStudents = (bundle['students'] as List?) ?? [];
      final rawTemplates = (bundle['templates'] as List?) ?? [];
      final rawTodayAttendance = (bundle['today_attendance'] as List?) ?? [];

      final arcfaceByStudent = <String, List<List<double>>>{};
      final legacyByStudent = <String, List<double>>{};
      for (final t in rawTemplates) {
        if (t is! Map) continue;
        final uuid = t['student_uuid']?.toString();
        final emb = t['embedding'];
        if (uuid == null || emb is! List || emb.isEmpty) continue;
        final vec = emb.map((e) => (e as num).toDouble()).toList();
        final dim = (t['embedding_dimension'] as num?)?.toInt() ?? vec.length;
        if (dim == 128) {
          arcfaceByStudent.putIfAbsent(uuid, () => []).add(vec);
        } else {
          legacyByStudent[uuid] = vec;
        }
      }

      final existingByUuid = {
        for (final s in existingStudents) s.studentUuid: s,
      };
      final studentEntries = <StudentsCompanion>[];
      final updatedStudentUuids = <String>{};
      int templatesUpdated = 0;

      for (final item in rawStudents) {
        if (item is! Map) continue;
        final s = Map<String, dynamic>.from(item);
        final uuid = s['student_uuid']?.toString() ?? '';
        if (uuid.isEmpty) continue;

        updatedStudentUuids.add(uuid);
        final arcList = arcfaceByStudent[uuid] ?? const [];
        final legacyVec = legacyByStudent[uuid];
        if (arcList.isNotEmpty || legacyVec != null) {
          templatesUpdated++;
        }

        final existingEmbedding =
            runFullSync ? null : existingByUuid[uuid]?.embedding;
        final embJson = _mergeEmbeddingJson(
          existingJson: existingEmbedding,
          newArcFace: arcList,
          newLegacy: legacyVec,
        );

        studentEntries.add(
          StudentsCompanion.insert(
            studentUuid: uuid,
            name: s['name']?.toString() ?? '',
            rollNumber: s['roll_number']?.toString() ?? '',
            college: Value(
              s['campus_code']?.toString() ?? s['college']?.toString(),
            ),
            hostelCode: Value(s['hostel_code']?.toString()),
            hostelId: Value(s['hostel_id'] as int?),
            roomNumber: Value(s['room_number']?.toString()),
            department: Value(s['department']?.toString()),
            academicYear: Value(s['academic_year']?.toString()),
            year: Value(s['year'] as int?),
            embedding: Value(embJson),
            isActive: Value(s['is_active'] as bool? ?? true),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
      }

      if (runFullSync) {
        await _db.replaceAllStudents(studentEntries);
      } else {
        if (studentEntries.isNotEmpty) {
          await _db.upsertStudentsBatch(studentEntries);
        }
        // Apply template-only changes for students whose profile row was unchanged
        final templateOnlyUuids = {
          ...arcfaceByStudent.keys,
          ...legacyByStudent.keys,
        }.where((uuid) => !updatedStudentUuids.contains(uuid));
        for (final uuid in templateOnlyUuids) {
          final merged = _mergeEmbeddingJson(
            existingJson: existingByUuid[uuid]?.embedding,
            newArcFace: arcfaceByStudent[uuid] ?? const [],
            newLegacy: legacyByStudent[uuid],
          );
          if (merged != null) {
            templatesUpdated++;
            await _db.updateStudentEmbedding(uuid, merged);
          }
        }
      }

      // Sync today's attendance into SQLite so duplicate meals are blocked immediately
      final todayEntries = <MealLogsCompanion>[];
      for (final item in rawTodayAttendance) {
        if (item is! Map) continue;
        final a = Map<String, dynamic>.from(item);
        final studentUuid = a['student_uuid']?.toString() ?? '';
        final meal = a['meal']?.toString() ?? '';
        final dateStr = a['date']?.toString() ?? '';
        if (studentUuid.isEmpty || meal.isEmpty || dateStr.isEmpty) continue;

        todayEntries.add(
          MealLogsCompanion.insert(
            attendanceUuid: Value(a['attendance_uuid']?.toString()),
            studentUuid: studentUuid,
            name: a['name']?.toString() ?? '',
            rollNumber: a['roll_number']?.toString() ?? '',
            college: Value(a['campus_code']?.toString()),
            hostelCode: Value(a['hostel_code']?.toString()),
            department: Value(a['department']?.toString()),
            year: Value(a['year'] as int?),
            meal: meal,
            date: dateStr,
            timestamp: DateTime.tryParse(a['timestamp']?.toString() ?? '') ??
                DateTime.now().toUtc(),
            verificationMethod: Value(
              a['verification_method']?.toString() ?? 'Face Recognition',
            ),
            matchScore: Value((a['match_score'] as num?)?.toDouble()),
            isSynced: const Value(true),
          ),
        );
      }
      await _db.upsertSyncedMealLogs(todayEntries);

      final serverTime = bundle['server_time']?.toString();
      await metaBox.put(
        'last_students_sync',
        (serverTime != null && DateTime.tryParse(serverTime) != null)
            ? serverTime
            : DateTime.now().toUtc().toIso8601String(),
      );

      await loadFaceCacheFromSqlite();

      debugPrint(
        'SQLITE ${runFullSync ? "FULL" : "DELTA"} SYNC COMPLETED: '
        '${studentEntries.length} students, $templatesUpdated face embeddings.',
      );
      return {
        'students': studentEntries.length,
        'templates': templatesUpdated,
      };
    } catch (e) {
      debugPrint('SQLITE SYNC DOWN ERROR: $e');
      rethrow;
    }
  }

  // -----------------------------------------------------------------------
  // UPLOAD: Mark Attendance in SQLite + Sync to Central Backend
  // -----------------------------------------------------------------------
  Future<Map<String, dynamic>> recordMealAttendance({
    required String studentUuid,
    required String name,
    required String rollNumber,
    required String meal,
    required String date,
    String? campusCode,
    String? hostelCode,
    String? department,
    int? year,
    String verificationMethod = 'Face Recognition',
    double? matchScore,
    String? deviceId,
  }) async {
    // 1. Fast local SQLite duplicate check (student_uuid + date + meal)
    final existing = await _db.findMealLog(
      studentUuid: studentUuid,
      date: date,
      meal: meal,
    );
    if (existing != null) {
      return {
        'status': 'duplicate',
        'message': 'Attendance already marked for this meal ($meal).',
      };
    }

    final attUuid = const Uuid().v4();
    final now = DateTime.now().toUtc();

    // 2. Save locally in SQLite first (isSynced = false)
    await _db.insertMealLog(
      MealLogsCompanion.insert(
        attendanceUuid: Value(attUuid),
        studentUuid: studentUuid,
        name: name,
        rollNumber: rollNumber,
        college: Value(campusCode),
        hostelCode: Value(hostelCode),
        department: Value(department),
        year: Value(year),
        meal: meal,
        date: date,
        timestamp: now,
        verificationMethod: Value(verificationMethod),
        matchScore: Value(matchScore),
        isSynced: const Value(false),
      ),
    );

    // 3. Try immediate upload to central PostgreSQL backend
    try {
      final res = await ApiService.recordAttendance(
        studentUuid: studentUuid,
        meal: meal,
        date: date,
        attendanceUuid: attUuid,
        verificationMethod: verificationMethod,
        matchScore: matchScore,
        deviceId: deviceId ?? 'android_warden_device',
      );

      await _db.markMealLogSynced(studentUuid: studentUuid, date: date, meal: meal);

      return {
        'status': 'synced',
        'message': '$name – $meal marked & synced to server.',
        'data': res,
      };
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('409') || msg.contains('already marked')) {
        await _db.markMealLogSynced(studentUuid: studentUuid, date: date, meal: meal);
        return {
          'status': 'duplicate',
          'message': 'Attendance already marked for this meal ($meal).',
        };
      }

      debugPrint('Offline/unreachable – meal log queued in SQLite: $attUuid');
      return {
        'status': 'offline_queued',
        'message': '$name – $meal saved in SQLite. Will sync automatically when online.',
      };
    }
  }

  // -----------------------------------------------------------------------
  // FLUSH UNSYNCED SQLITE MEAL LOGS TO CENTRAL BACKEND
  // -----------------------------------------------------------------------
  Future<int> flushOfflineAttendance() async {
    if (_isSyncing) return 0;
    _isSyncing = true;

    try {
      final token = await ApiService.getSavedToken();
      if (token == null || token.isEmpty) {
        _isSyncing = false;
        return 0;
      }
      final unsynced = await _db.getUnsyncedMealLogs();
      if (unsynced.isEmpty) {
        _isSyncing = false;
        return 0;
      }

      final items = unsynced.map((row) {
        return <String, dynamic>{
          'attendance_uuid': row.attendanceUuid ?? const Uuid().v4(),
          'student_uuid': row.studentUuid,
          'meal': row.meal,
          'date': row.date,
          'timestamp': row.timestamp.toUtc().toIso8601String(),
          'verification_method': row.verificationMethod,
          'match_score': row.matchScore,
          'device_id': 'android_warden_device',
        };
      }).toList();

      debugPrint('FLUSHING ${items.length} SQLITE MEAL LOGS TO BACKEND...');
      final result = await ApiService.batchSyncAttendance(items);

      final syncedUuids = (result['synced_uuids'] as List?)?.cast<String>() ?? [];
      final duplicates = (result['duplicates'] as List?)?.cast<String>() ?? [];
      final allDone = [...syncedUuids, ...duplicates];

      await _db.markMealLogsSyncedByUuid(allDone);

      debugPrint('SQLITE FLUSH COMPLETE: ${allDone.length} records synced.');
      _isSyncing = false;
      return allDone.length;
    } catch (e) {
      debugPrint('SQLITE FLUSH FAILED: $e');
      _isSyncing = false;
      return 0;
    }
  }

  Future<int> getPendingOfflineCount() async {
    return _db.countUnsyncedMealLogs();
  }
}
