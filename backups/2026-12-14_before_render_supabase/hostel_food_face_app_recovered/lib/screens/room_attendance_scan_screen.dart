import 'dart:async';

import 'package:camera/camera.dart';
import 'package:face_detection_tflite/face_detection_tflite.dart' as face_tflite;
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:uuid/uuid.dart';

import '../face_embedding_service.dart';
import '../services/room_attendance_api_service.dart';
import '../services/room_sync_service.dart';
import '../services/sync_service.dart';

class RoomAttendanceScanScreen extends StatefulWidget {
  final Map<String, dynamic> hostel;
  final Map<String, dynamic> floor;
  final Map<String, dynamic> room;

  const RoomAttendanceScanScreen({
    super.key,
    required this.hostel,
    required this.floor,
    required this.room,
  });

  @override
  State<RoomAttendanceScanScreen> createState() => _RoomAttendanceScanScreenState();
}

class _RoomAttendanceScanScreenState extends State<RoomAttendanceScanScreen> {
  CameraController? _cameraController;
  face_tflite.FaceDetector? _faceDetector;
  FaceEmbeddingService? _embeddingService;

  bool _cameraReady = false;
  String? _cameraError;
  bool _isScanning = false;
  String _statusMessage = 'Initializing rear camera...';

  int? _sessionId;
  final String _sessionType = 'Night';
  Map<String, dynamic>? _summary;

  String? _bannerText;
  Color _bannerColor = Colors.blueGrey;
  Map<String, dynamic>? _lastStudentInfo;

  @override
  void initState() {
    super.initState();
    _initRoomSessionAndRearCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector?.dispose();
    _embeddingService?.close();
    super.dispose();
  }

  Future<void> _initRoomSessionAndRearCamera() async {
    _embeddingService = FaceEmbeddingService();
    try {
      // 1. Start session on backend (or continue offline if unreachable)
      try {
        final sess = await RoomAttendanceApiService.startSession(
          roomId: widget.room['id'] as int,
          sessionType: _sessionType,
        );
        _sessionId = sess['session_id'] as int?;
        _summary = sess;
      } catch (_) {
        _statusMessage = 'Offline mode: scans will queue locally.';
      }

      // 2. MANDATORY REAR CAMERA SELECTION (NEVER FALL BACK TO FRONT)
      final allCameras = await availableCameras();
      final rearCameras = allCameras
          .where((c) => c.lensDirection == CameraLensDirection.back)
          .toList();
      if (rearCameras.isEmpty) {
        if (mounted) {
          setState(() {
            _cameraError = 'No rear camera (CameraLensDirection.back) found on this device. Room Attendance requires the rear camera.';
            _statusMessage = _cameraError!;
          });
        }
        return;
      }

      final rearCam = rearCameras.first;
      final controller = CameraController(
        rearCam,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      _cameraController = controller;
      await controller.initialize();

      _faceDetector = await face_tflite.FaceDetector.create(
        model: face_tflite.FaceDetectionModel.backCamera,
        minFaceSize: 0.12,
      );
      await _embeddingService!.loadArcFaceModel();

      if (SyncService.instance.cachedFaces.isEmpty) {
        try {
          await SyncService.instance.syncDownStudentsAndTemplates();
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          _cameraReady = true;
          _statusMessage = 'Rear camera ready. Point at student and tap Scan Face.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _cameraError = 'Rear camera initialization failed: $e';
          _statusMessage = _cameraError!;
        });
      }
    }
  }

  Future<void> _scanStudentFace() async {
    if (_isScanning || !_cameraReady || _cameraController == null || _faceDetector == null) return;
    setState(() {
      _isScanning = true;
      _statusMessage = 'Capturing & verifying face...';
    });

    try {
      final photo = await _cameraController!.takePicture();
      final bytes = await photo.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        setState(() => _statusMessage = 'Invalid camera frame – Try again.');
        return;
      }

      final faces = await _faceDetector!.detectFacesFromBytes(
        bytes,
        mode: face_tflite.FaceDetectionMode.standard,
      );
      if (faces.length != 1) {
        setState(() {
          _bannerText = 'IDENTITY NOT VERIFIED';
          _bannerColor = Colors.red;
          _lastStudentInfo = null;
          _statusMessage = faces.isEmpty
              ? 'No face detected – Point rear camera clearly at student.'
              : 'Multiple faces detected – Scan one student at a time.';
        });
        return;
      }

      final qualityErr = FaceEmbeddingService.validateFaceQuality(
        faces.first,
        imageWidth: decoded.width,
        imageHeight: decoded.height,
      );
      if (qualityErr != null) {
        setState(() => _statusMessage = qualityErr);
        return;
      }

      final cached = SyncService.instance.cachedFaces;
      if (cached.isEmpty) {
        setState(() => _statusMessage = 'No student face templates cached. Tap Sync first.');
        return;
      }

      final useArcFace = cached.any((s) => s.hasArcFace);
      final liveEmbedding = useArcFace
          ? _embeddingService!.getArcFaceEmbeddingFromImage(decoded, face: faces.first)
          : await _embeddingService!.getEmbedding(photo.path, detector: _faceDetector);

      if (liveEmbedding == null) {
        setState(() => _statusMessage = 'Could not align face cleanly – Retry.');
        return;
      }

      final matchRes = _embeddingService!.matchEmbedding3Outcome(
        liveEmbedding: liveEmbedding,
        candidates: cached.map((e) => e.toMap()),
        verifiedThreshold: useArcFace ? 0.58 : 0.83,
        ambiguousFloor: useArcFace ? 0.45 : 0.72,
        minMargin: useArcFace ? 0.08 : 0.05,
      );

      final eventUuid = const Uuid().v4();
      final now = DateTime.now().toUtc();

      if (matchRes.decision != MatchDecision.verified || matchRes.matchedStudent == null) {
        if (_sessionId != null) {
          await RoomAttendanceApiService.verifyStudent(
            sessionId: _sessionId!,
            eventUuid: eventUuid,
            studentUuid: null,
            verificationMethod: 'Unknown Rejected',
            matchScore: matchRes.bestScore > 0 ? matchRes.bestScore : 0.0,
            verifiedAt: now,
          ).catchError((_) => <String, dynamic>{});
        }
        if (mounted) {
          setState(() {
            _bannerText = 'IDENTITY NOT VERIFIED';
            _bannerColor = Colors.red;
            _lastStudentInfo = null;
            _statusMessage = matchRes.reason;
          });
        }
        return;
      }

      final matched = matchRes.matchedStudent!;
      final studentUuid = (matched['student_uuid'] ?? matched['id']).toString();

      try {
        if (_sessionId == null) {
          final sess = await RoomAttendanceApiService.startSession(
            roomId: widget.room['id'] as int,
            sessionType: _sessionType,
          );
          _sessionId = sess['session_id'] as int?;
        }
        final apiRes = await RoomAttendanceApiService.verifyStudent(
          sessionId: _sessionId!,
          eventUuid: eventUuid,
          studentUuid: studentUuid,
          verificationMethod: 'Face Recognition',
          matchScore: matchRes.bestScore,
          verifiedAt: now,
        );
        final updatedSummary = await RoomAttendanceApiService.getSession(_sessionId!);

        final status = (apiRes['attendance_status'] ?? '').toString();
        final banner = (apiRes['display_banner'] ?? status).toString();
        final stuInfo = apiRes['student'] as Map<String, dynamic>?;

        if (mounted) {
          setState(() {
            _summary = updatedSummary;
            _bannerText = banner;
            _bannerColor = status == 'PRESENT_CORRECT_ROOM'
                ? Colors.green
                : (status == 'PRESENT_MISMATCH' || status == 'OUTSIDE_HOSTEL_FLAG' ? Colors.orange : Colors.blueGrey);
            _lastStudentInfo = stuInfo ?? matched;
            _statusMessage = banner;
          });
        }
      } catch (_) {
        // Offline fallback: store in isolated room_attendance_queue
        await RoomSyncService.instance.enqueueEvent({
          'event_uuid': eventUuid,
          'session_id': _sessionId,
          'room_id': widget.room['id'],
          'session_date': DateTime.now().toIso8601String().substring(0, 10),
          'session_type': _sessionType,
          'student_uuid': studentUuid,
          'verification_method': 'Face Recognition',
          'match_score': matchRes.bestScore,
          'verified_at': now.toIso8601String(),
        });
        final officialRoom = (matched['room_number'] ?? '').toString();
        final targetRoom = (widget.room['room_number'] ?? '').toString();
        final isMatch = officialRoom == targetRoom;
        if (mounted) {
          setState(() {
            _bannerText = isMatch
                ? 'PRESENT – CORRECT ROOM (OFFLINE QUEUED)'
                : 'PRESENT – ROOM MISMATCH (OFFLINE QUEUED)';
            _bannerColor = isMatch ? Colors.green : Colors.orange;
            _lastStudentInfo = {
              ...matched,
              'official_room': officialRoom,
              'observed_room': targetRoom,
            };
            _statusMessage = 'Saved offline for sync.';
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _statusMessage = 'Scan error: $e');
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<void> _finalizeSession() async {
    if (_sessionId != null) {
      try {
        final finalSum = await RoomAttendanceApiService.finalizeSession(_sessionId!);
        _summary = finalSum;
      } catch (_) {}
    }
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Room ${widget.room['room_number']} Summary'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Assigned: ${_summary?['total_assigned'] ?? widget.room['assigned_count'] ?? 0}'),
            Text('Verified Present: ${_summary?['verified_present'] ?? 0}'),
            Text('Not Yet Verified: ${_summary?['not_yet_verified'] ?? 0}'),
            Text('Visitors (Other Rooms): ${_summary?['visitors_from_other_rooms'] ?? 0}'),
            Text('Unknown / Rejected: ${_summary?['unknown_rejected_scans'] ?? 0}'),
            Text('Status: ${_summary?['session_status'] ?? 'Offline Queued'}'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        title: Text('${widget.hostel['hostel_name']} • Room ${widget.room['room_number']} (Rear Cam)'),
      ),
      body: Column(
        children: [
          // Rear Camera Preview
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              color: Colors.black,
              child: _cameraError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(_cameraError!, style: const TextStyle(color: Colors.redAccent), textAlign: TextAlign.center),
                      ),
                    )
                  : (_cameraReady && _cameraController != null)
                      ? CameraPreview(_cameraController!)
                      : const Center(child: CircularProgressIndicator(color: Colors.white)),
            ),
          ),

          // Status, Banner & Controls
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_bannerText != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: _bannerColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _bannerColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_bannerText!, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: _bannerColor)),
                          if (_lastStudentInfo != null) ...[
                            const SizedBox(height: 4),
                            Text('${_lastStudentInfo!['name'] ?? ''} (${_lastStudentInfo!['student_id'] ?? _lastStudentInfo!['roll_number'] ?? ''})'),
                            Text(
                              'Official Room: ${_lastStudentInfo!['official_room'] ?? _lastStudentInfo!['room_number'] ?? 'N/A'}  |  Detected Room: ${_lastStudentInfo!['observed_room'] ?? widget.room['room_number']}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ],
                      ),
                    ),
                  Text(_statusMessage, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  if (_summary != null)
                    Text(
                      'Assigned: ${_summary!['total_assigned']} • Present: ${_summary!['verified_present']} • Visitors: ${_summary!['visitors_from_other_rooms']} • Unknown: ${_summary!['unknown_rejected_scans']}',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                    ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A8A), foregroundColor: Colors.white),
                      onPressed: (_cameraReady && !_isScanning) ? _scanStudentFace : null,
                      icon: const Icon(Icons.camera_rear),
                      label: Text(_isScanning ? 'Verifying...' : 'Scan Student Face'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: _finalizeSession,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('END ROOM ATTENDANCE'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
