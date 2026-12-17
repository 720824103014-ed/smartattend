import 'dart:io';

import 'package:camera/camera.dart';
import 'package:face_detection_tflite/face_detection_tflite.dart' as face_tflite;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../face_embedding_service.dart';
import '../services/api_service.dart';
import '../tools/face_dataset_evaluator.dart';
import 'admin_room_attendance_view.dart';
import 'login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedNavIndex = 0;
  bool _filterFaceReenrollmentOnOpen = false;
  bool _isLoading = true;
  String? _errorMessage;

  Map<String, dynamic> _summary = {};
  List<Map<String, dynamic>> _campuses = [];
  List<Map<String, dynamic>> _hostels = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final summaryFuture = ApiService.getDashboardSummary(role: 'admin');
      final campusesFuture = ApiService.getCampuses();
      final hostelsFuture = ApiService.getHostels();

      final results = await Future.wait([summaryFuture, campusesFuture, hostelsFuture]);

      if (!mounted) return;
      setState(() {
        _summary = results[0] as Map<String, dynamic>;
        _campuses = results[1] as List<Map<String, dynamic>>;
        _hostels = results[2] as List<Map<String, dynamic>>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _handleLogout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen(role: 'admin')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // ==================== SIDEBAR (16 MODULES) ====================
          Container(
            width: 270,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 10, offset: const Offset(2, 0)),
              ],
            ),
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Color(0xFF1E293B))),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.school, color: Colors.white, size: 26),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SMARTATTEND',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 1.1),
                            ),
                            Text(
                              'Smart Campus Suite • HIT & HICET',
                              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 16 Sidebar Modules
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    children: [
                      _navItem(0, Icons.dashboard_outlined, '1. Dashboard'),
                      _navItem(1, Icons.person_add_alt_1_outlined, '2. Student Enrollment'),
                      _navItem(2, Icons.people_alt_outlined, '3. Student Management'),
                      _navItem(3, Icons.face_retouching_natural, '4. Face Registration'),
                      _navItem(4, Icons.how_to_reg_outlined, '5. Attendance Records'),
                      _navItem(5, Icons.today_outlined, '6. Daily Reports'),
                      _navItem(6, Icons.date_range_outlined, '7. Weekly Reports'),
                      _navItem(7, Icons.calendar_month_outlined, '8. Monthly Reports'),
                      _navItem(8, Icons.domain_outlined, '9. Campus Analytics'),
                      _navItem(9, Icons.apartment_outlined, '10. Hostel Analytics'),
                      _navItem(10, Icons.file_download_outlined, '11. Excel Downloads'),
                      _navItem(11, Icons.badge_outlined, '12. Warden Management'),
                      _navItem(12, Icons.devices_outlined, '13. Device Synchronization'),
                      _navItem(13, Icons.history_outlined, '14. Audit Logs'),
                      _navItem(14, Icons.settings_outlined, '15. Settings'),
                      _navItem(15, Icons.meeting_room_outlined, '16. Room Attendance (C2)'),
                    ],
                  ),
                ),

                // Logout Item (#16)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0xFF1E293B))),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.logout, color: Colors.redAccent, size: 22),
                    title: const Text('16. Logout', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    onTap: _handleLogout,
                  ),
                ),
              ],
            ),
          ),

          // ==================== MAIN CONTENT ====================
          Expanded(
            child: Container(
              color: const Color(0xFFF8FAFC),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline, color: Colors.red, size: 48),
                              const SizedBox(height: 12),
                              Text(_errorMessage!, style: const TextStyle(fontSize: 16)),
                              const SizedBox(height: 16),
                              ElevatedButton(onPressed: _loadInitialData, child: const Text('Retry')),
                            ],
                          ),
                        )
                      : _buildActiveModule(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final isSelected = _selectedNavIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? Colors.white : const Color(0xFF94A3B8), size: 20),
        title: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFFCBD5E1),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
        dense: true,
        onTap: () => setState(() => _selectedNavIndex = index),
      ),
    );
  }

  Widget _buildActiveModule() {
    switch (_selectedNavIndex) {
      case 0:
        return _buildDashboardOverview();
      case 1:
        return _EnrollmentDesktopView(campuses: _campuses, hostels: _hostels, onStudentEnrolled: _loadInitialData);
      case 2:
        return _StudentManagementDesktopView(campuses: _campuses, hostels: _hostels);
      case 3:
        return _FaceRegistrationDesktopView(
          campuses: _campuses,
          hostels: _hostels,
          initialOnlyNeedsReenrollment: _filterFaceReenrollmentOnOpen,
        );
      case 4:
        return _AttendanceRecordsDesktopView(campuses: _campuses, hostels: _hostels);
      case 5:
        return const _DailyReportDesktopView();
      case 6:
        return const _WeeklyReportDesktopView();
      case 7:
        return const _MonthlyReportDesktopView();
      case 8:
        return const _CampusAnalyticsDesktopView();
      case 9:
        return const _HostelAnalyticsDesktopView();
      case 10:
        return const _ExcelDownloadsDesktopView();
      case 11:
        return _WardenManagementDesktopView(hostels: _hostels);
      case 12:
        return const _DeviceSyncDesktopView();
      case 13:
        return const _AuditLogsDesktopView();
      case 14:
        return _SettingsDesktopView(campuses: _campuses, hostels: _hostels);
      case 15:
        return const AdminRoomAttendanceView();
      default:
        return _buildDashboardOverview();
    }
  }

  // =========================================================================
  // MODULE 1: DASHBOARD OVERVIEW
  // =========================================================================
  Widget _buildDashboardOverview() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Administrative Command Center', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  const SizedBox(height: 4),
                  Text('Centralized Hostel Food & Face Attendance Platform • Hindusthan Educational Institutions', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Refresh Live Data'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                onPressed: _loadInitialData,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Enrolled Students Overview
          if ((_summary['needs_reenrollment_students'] as int? ?? 0) > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.shade300),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.orange.shade900),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${_summary['needs_reenrollment_students']} active student(s) need ArcFace 128-d re-enrolment '
                      '(${_summary['legacy_only_students'] ?? 0} legacy 192-d only — face recognition skips them until re-enrolled; use Manual verification meanwhile).',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange.shade800,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.face_retouching_natural, size: 18),
                    label: const Text('Open Re-enrolment Queue'),
                    onPressed: () => setState(() {
                      _filterFaceReenrollmentOnOpen = true;
                      _selectedNavIndex = 3;
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          Row(
            children: [
              _metricCard('Total Students', '${_summary['total_students'] ?? 0}', Icons.groups, const Color(0xFF3B82F6)),
              const SizedBox(width: 16),
              _metricCard('HIT Students', '${_summary['hit_students'] ?? 0}', Icons.account_balance, const Color(0xFF10B981)),
              const SizedBox(width: 16),
              _metricCard('HICET Students', '${_summary['hicet_students'] ?? 0}', Icons.domain, const Color(0xFF8B5CF6)),
              const SizedBox(width: 16),
              _metricCard("Today's Total Meals", '${_summary['today_attendance'] ?? 0}', Icons.restaurant, const Color(0xFFF59E0B)),
            ],
          ),
          const SizedBox(height: 24),

          // Shared Hostels Distribution Cards
          const Text('Common Shared Hostels Distribution', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 6),
          const Text('Both HIT and HICET students share these 9 common hostels.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: ((_summary['hostel_breakdown'] as List?) ?? []).map((item) {
              final h = item as Map<String, dynamic>;
              return SizedBox(
                width: 170,
                child: Row(
                  children: [
                    _hostelCard(h['hostel_name']?.toString() ?? '', h['students'] ?? 0),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Today's Meal Consumption Sessions
          const Text("Today's Meal Consumption Sessions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 12),
          Row(
            children: [
              _mealSessionCard('Breakfast', _summary['today_breakfast_attendance'] ?? 0, Icons.breakfast_dining, Colors.amber.shade700),
              const SizedBox(width: 16),
              _mealSessionCard('Lunch', _summary['today_lunch_attendance'] ?? 0, Icons.lunch_dining, Colors.green.shade700),
              const SizedBox(width: 16),
              _mealSessionCard('Snacks', _summary['today_snacks_attendance'] ?? 0, Icons.bakery_dining, Colors.orange.shade700),
              const SizedBox(width: 16),
              _mealSessionCard('Dinner', _summary['today_dinner_attendance'] ?? 0, Icons.dinner_dining, Colors.indigo.shade700),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _hostelCard(String name, int count) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        child: Column(
          children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF334155))),
            const SizedBox(height: 6),
            Text('$count', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
            const Text('Students', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
          ],
        ),
      ),
    );
  }

  Widget _mealSessionCard(String meal, int count, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: color)),
                const SizedBox(height: 2),
                Text('$count meals', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// MODULE 2: STUDENT ENROLLMENT (DESKTOP LIVE FACE RECOGNITION)
// =========================================================================
class _EnrollmentDesktopView extends StatefulWidget {
  final List<Map<String, dynamic>> campuses;
  final List<Map<String, dynamic>> hostels;
  final VoidCallback onStudentEnrolled;

  const _EnrollmentDesktopView({
    required this.campuses,
    required this.hostels,
    required this.onStudentEnrolled,
  });

  @override
  State<_EnrollmentDesktopView> createState() => _EnrollmentDesktopViewState();
}

class _EnrollmentDesktopViewState extends State<_EnrollmentDesktopView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rollController = TextEditingController();
  final _roomController = TextEditingController();

  int? _selectedCampusId;
  int? _selectedHostelId;
  String _selectedDept = 'CSE';
  String _selectedYear = 'Year 1';

  CameraController? _cameraController;
  face_tflite.FaceDetector? _faceDetector;
  bool _isDetecting = false;
  int _faceCount = 0;
  String _cameraStatus = 'Initializing desktop camera...';
  bool _isSaving = false;

  final List<String> _departments = ['CSE', 'IT', 'AI&DS', 'ECE', 'EEE', 'Mechanical', 'Civil', 'Other'];
  final List<String> _academicYears = ['Year 1', 'Year 2', 'Year 3', 'Year 4'];

  @override
  void initState() {
    super.initState();
    if (widget.campuses.isNotEmpty) {
      _selectedCampusId = widget.campuses.first['id'] as int;
    }
    if (widget.hostels.isNotEmpty) {
      _selectedHostelId = widget.hostels.first['id'] as int;
    }
    _initCamera();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _faceDetector = null;
    _nameController.dispose();
    _rollController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _cameraStatus = 'No desktop camera detected.');
        return;
      }

      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      _cameraController = controller;

      _faceDetector = await face_tflite.FaceDetector.create(
        model: face_tflite.FaceDetectionModel.frontCamera,
        minFaceSize: 0.12,
      );

      await controller.initialize();
      if (!mounted) return;

      setState(() => _cameraStatus = 'Look into the camera');
      await controller.startImageStream(_processFrame);
    } catch (e) {
      if (mounted) setState(() => _cameraStatus = 'Camera initialization error: $e');
    }
  }

  Future<void> _processFrame(CameraImage image) async {
    if (_isDetecting || _faceDetector == null) return;
    _isDetecting = true;

    try {
      final faces = await _faceDetector!.detectFacesFromCameraImage(
        image,
        mode: face_tflite.FaceDetectionMode.fast,
        maxDim: 640,
      );

      if (!mounted) return;
      setState(() {
        _faceCount = faces.length;
        if (faces.isEmpty) {
          _cameraStatus = 'No face detected';
        } else if (faces.length == 1) {
          _cameraStatus = 'Face aligned - Ready to capture';
        } else {
          _cameraStatus = '${faces.length} faces detected - Only one student allowed';
        }
      });
    } catch (_) {
    } finally {
      _isDetecting = false;
    }
  }

  Future<bool> _confirmDuplicateFaceWarning(
    BuildContext context,
    List<dynamic> matches,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800),
            const SizedBox(width: 8),
            const Expanded(child: Text('Similar Face Already Enrolled')),
          ],
        ),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'The captured face closely matches existing student(s). '
                'Registering a duplicate face can cause false matches during attendance.',
              ),
              const SizedBox(height: 12),
              ...matches.take(3).map((m) {
                final item = Map<String, dynamic>.from(m as Map);
                final sim = ((item['similarity'] as num?)?.toDouble() ?? 0.0) * 100;
                return Card(
                  color: Colors.orange.shade50,
                  child: ListTile(
                    dense: true,
                    title: Text(
                      '${item['name']} (${item['roll_number']})',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'ID: ${item['student_id'] ?? 'N/A'} • Hostel ${item['hostel_code'] ?? ''} • Similarity: ${sim.toStringAsFixed(1)}%',
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel & Re-capture'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade800,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Proceed Anyway'),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _captureAndRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSaving) return;

    if (_faceCount != 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Exactly ONE visible face is required for registration.'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _cameraStatus = 'Capturing quality-checked ArcFace templates...';
    });

    FaceEmbeddingService? embeddingService;
    try {
      if (_cameraController!.value.isStreamingImages) {
        await _cameraController!.stopImageStream();
      }

      setState(() => _cameraStatus = 'Capturing 5 ArcFace 128-d templates...');
      embeddingService = FaceEmbeddingService();
      final templates = await _captureArcFaceTemplateBatch(
        cameraController: _cameraController!,
        detector: _faceDetector!,
        embeddingService: embeddingService,
        onStatus: (msg) {
          if (mounted) setState(() => _cameraStatus = msg);
        },
      );

      // Warn before creating student if face closely matches an existing student
      if (mounted) setState(() => _cameraStatus = 'Checking for duplicate enrolled faces...');
      final dupCheck = await ApiService.checkFaceDuplicate(templates: templates);
      final matches = (dupCheck['matches'] as List?) ?? [];
      if (dupCheck['has_match'] == true && matches.isNotEmpty) {
        if (!mounted) return;
        final proceed = await _confirmDuplicateFaceWarning(context, matches);
        if (!proceed) {
          if (mounted) {
            setState(() {
              _isSaving = false;
              _cameraStatus = 'Cancelled due to similar existing face.';
            });
          }
          return;
        }
      }

      final studentUuid = const Uuid().v4();
      final yearNum = int.tryParse(_selectedYear.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;

      // 1. Create Student Profile in PostgreSQL
      setState(() => _cameraStatus = 'Uploading profile to Central PostgreSQL...');
      final createdStudent = await ApiService.createStudent(
        studentUuid: studentUuid,
        name: _nameController.text.trim(),
        rollNumber: _rollController.text.trim(),
        campusId: _selectedCampusId!,
        hostelId: _selectedHostelId!,
        roomNumber: _roomController.text.trim(),
        department: _selectedDept,
        academicYear: _selectedYear,
        year: yearNum,
      );

      // 2. Upload 5 ArcFace-MobileFaceNet-v1 Biometric Templates to PostgreSQL
      setState(() => _cameraStatus = 'Registering ${templates.length} ArcFace templates in backend...');
      await ApiService.saveFaceTemplatesBatch(
        studentUuid: studentUuid,
        templates: templates,
      );

      final assignedId = createdStudent['student_id'] ?? '';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Student ${_nameController.text} (${_rollController.text}) registered!${assignedId.toString().isNotEmpty ? ' Unique ID: $assignedId' : ''}'),
          backgroundColor: Colors.green,
        ),
      );

      _nameController.clear();
      _rollController.clear();
      _roomController.clear();
      widget.onStudentEnrolled();

      setState(() {
        _isSaving = false;
        _cameraStatus = 'Student enrolled successfully!';
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Enrollment Failed: $e'), backgroundColor: Colors.red),
        );
        setState(() {
          _isSaving = false;
          _cameraStatus = 'Enrollment failed. Try again.';
        });
      }
    } finally {
      embeddingService?.close();
      if (_cameraController != null && _cameraController!.value.isInitialized && !_cameraController!.value.isStreamingImages) {
        try {
          await _cameraController!.startImageStream(_processFrame);
        } catch (_) {}
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Student Face Enrollment', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 4),
          const Text('Capture student biometrics with quality validation and register into central database.', style: TextStyle(color: Color(0xFF64748B))),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Camera Preview & Face Quality
              Expanded(
                flex: 5,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 380,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: (_cameraController != null && _cameraController!.value.isInitialized)
                            ? CameraPreview(_cameraController!)
                            : Center(
                                child: Text(_cameraStatus, style: const TextStyle(color: Colors.white70)),
                              ),
                      ),
                      const SizedBox(height: 16),
                      // Status Bar
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: _faceCount == 1 ? Colors.green.shade50 : Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: _faceCount == 1 ? Colors.green.shade300 : Colors.amber.shade300),
                        ),
                        child: Row(
                          children: [
                            Icon(_faceCount == 1 ? Icons.check_circle : Icons.info, color: _faceCount == 1 ? Colors.green : Colors.amber.shade800, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _cameraStatus,
                                style: TextStyle(fontWeight: FontWeight.w600, color: _faceCount == 1 ? Colors.green.shade900 : Colors.amber.shade900),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 24),

              // Right: Controlled Enrollment Form
              Expanded(
                flex: 6,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Student Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'Full Name *', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _rollController,
                          decoration: const InputDecoration(labelText: 'Roll Number * (Must be unique)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.tag)),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Roll number is required' : null,
                        ),
                        const SizedBox(height: 16),

                        // Controlled Campus Dropdown (HIT / HICET)
                        DropdownButtonFormField<int>(
                          initialValue: _selectedCampusId,
                          decoration: const InputDecoration(labelText: 'Campus * (Mandatory selection)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.school)),
                          items: widget.campuses.map((c) {
                            return DropdownMenuItem<int>(
                              value: c['id'] as int,
                              child: Text('${c['campus_code']} – ${c['campus_name']}'),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedCampusId = val),
                          validator: (v) => v == null ? 'Select campus' : null,
                        ),
                        const SizedBox(height: 16),

                        // Controlled Shared Hostel Dropdown
                        DropdownButtonFormField<int>(
                          initialValue: _selectedHostelId,
                          decoration: const InputDecoration(labelText: 'Assigned Hostel * (Shared Hostels)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.apartment)),
                          items: widget.hostels.map((h) {
                            return DropdownMenuItem<int>(
                              value: h['id'] as int,
                              child: Text('${h['hostel_name']}'),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedHostelId = val),
                          validator: (v) => v == null ? 'Select hostel' : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _roomController,
                          decoration: const InputDecoration(
                            labelText: 'Room Number *',
                            hintText: 'e.g. A-101 or 204',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.meeting_room),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Room number is required' : null,
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _selectedDept,
                                decoration: const InputDecoration(labelText: 'Department', border: OutlineInputBorder()),
                                items: _departments.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                                onChanged: (val) => setState(() => _selectedDept = val!),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _selectedYear,
                                decoration: const InputDecoration(labelText: 'Academic Year', border: OutlineInputBorder()),
                                items: _academicYears.map((y) => DropdownMenuItem(value: y, child: Text(y))).toList(),
                                onChanged: (val) => setState(() => _selectedYear = val!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            icon: _isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.camera_alt),
                            label: Text(_isSaving ? 'Processing & Registering...' : 'Capture Face & Register Student', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                            onPressed: _isSaving ? null : _captureAndRegister,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// MODULE 3: STUDENT MANAGEMENT (SEARCH, FILTER, EDIT, TOGGLE STATUS)
// =========================================================================
class _StudentManagementDesktopView extends StatefulWidget {
  final List<Map<String, dynamic>> campuses;
  final List<Map<String, dynamic>> hostels;

  const _StudentManagementDesktopView({required this.campuses, required this.hostels});

  @override
  State<_StudentManagementDesktopView> createState() => _StudentManagementDesktopViewState();
}

class _StudentManagementDesktopViewState extends State<_StudentManagementDesktopView> {
  List<Map<String, dynamic>> _students = [];
  bool _isLoading = true;
  String? _loadError;
  String _searchQuery = '';
  int? _filterCampusId;
  int? _filterHostelId;

  @override
  void initState() {
    super.initState();
    _fetchStudents();
  }

  Future<void> _fetchStudents() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final list = await ApiService.getAllStudentsPaged(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        campusId: _filterCampusId,
        hostelId: _filterHostelId,
      );
      if (mounted) setState(() => _students = list);
    } catch (e) {
      if (mounted) {
        setState(() => _loadError = e.toString().replaceFirst('Exception: ', ''));
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _toggleStatus(String uuid, bool currentStatus) async {
    try {
      await ApiService.toggleStudentStatus(studentUuid: uuid, isActive: !currentStatus);
      _fetchStudents();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red));
    }
  }

  void _showEditStudentDialog(Map<String, dynamic> student) {
    final nameCtrl = TextEditingController(text: student['name']);
    final rollCtrl = TextEditingController(text: student['roll_number']);
    final roomCtrl = TextEditingController(text: student['room_number'] ?? '');
    final deptCtrl = TextEditingController(text: student['department']);
    int? campId = student['campus_id'] as int?;
    int? hostId = student['hostel_id'] as int?;
    String acadYear = student['academic_year'] ?? 'Year 1';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Student: ${student['name']}'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Student Name')),
                const SizedBox(height: 12),
                TextField(controller: rollCtrl, decoration: const InputDecoration(labelText: 'Roll Number')),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: campId,
                  decoration: const InputDecoration(labelText: 'Campus'),
                  items: widget.campuses.map((c) => DropdownMenuItem(value: c['id'] as int, child: Text(c['campus_code']))).toList(),
                  onChanged: (val) => campId = val,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: hostId,
                  decoration: const InputDecoration(labelText: 'Hostel'),
                  items: widget.hostels.map((h) => DropdownMenuItem(value: h['id'] as int, child: Text(h['hostel_name']))).toList(),
                  onChanged: (val) => hostId = val,
                ),
                const SizedBox(height: 12),
                TextField(controller: roomCtrl, decoration: const InputDecoration(labelText: 'Room Number')),
                const SizedBox(height: 12),
                TextField(controller: deptCtrl, decoration: const InputDecoration(labelText: 'Department')),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                await ApiService.updateStudent(
                  studentUuid: student['student_uuid'],
                  name: nameCtrl.text.trim(),
                  rollNumber: rollCtrl.text.trim(),
                  campusId: campId,
                  hostelId: hostId,
                  roomNumber: roomCtrl.text.trim(),
                  department: deptCtrl.text.trim(),
                  academicYear: acadYear,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                _fetchStudents();
              } catch (e) {
                if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadImportTemplate() async {
    try {
      final path = await ApiService.downloadExcelReport(
        endpoint: '/admin/students/import-template',
        defaultFilename: 'student_import_template.xlsx',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Template saved to: $path'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Template download failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _importExcelFile() async {
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xlsm'],
      );
      if (picked.isEmpty || picked.first.path == null) return;

      setState(() => _isLoading = true);
      final result = await ApiService.importStudentsExcel(picked.first.path!);
      await _fetchStudents();

      if (!mounted) return;
      final importedCount = result['imported_count'] ?? 0;
      final skippedCount = result['skipped_count'] ?? 0;
      final errors = (result['errors'] as List?) ?? [];

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Excel Student Import Summary'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Imported: $importedCount students (Unique IDs generated automatically)', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                const SizedBox(height: 4),
                Text('Skipped: $skippedCount rows', style: TextStyle(color: skippedCount > 0 ? Colors.orange.shade800 : Colors.grey)),
                const SizedBox(height: 8),
                const Text('Go to "4. Face Registration" to capture faces for the imported students.', style: TextStyle(fontSize: 12, color: Color(0xFF475569))),
                if (errors.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('Skipped Row Details:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 140,
                    child: ListView.builder(
                      itemCount: errors.length,
                      itemBuilder: (_, i) {
                        final err = errors[i];
                        return Text('• Row ${err['row']}: ${err['error']}', style: const TextStyle(fontSize: 12, color: Colors.red));
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Excel import failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _confirmAndDeleteStudent(Map<String, dynamic> student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text(
          'Permanently delete ${student['name']} (${student['roll_number']})?\nThis will also remove their face template.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ApiService.deleteStudent(student['student_uuid']);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted ${student['name']}'), backgroundColor: Colors.orange.shade800),
        );
      }
      _fetchStudents();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete failed: $e'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Student Database Management', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              Row(
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.download_outlined, size: 18),
                    label: const Text('Excel Template'),
                    onPressed: _downloadImportTemplate,
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.upload_file, size: 18),
                    label: const Text('Import Excel (.xlsx)'),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F766E), foregroundColor: Colors.white),
                    onPressed: _importExcelFile,
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(icon: const Icon(Icons.refresh, size: 18), label: const Text('Refresh'), onPressed: _fetchStudents),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Search & Filter Toolbar
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  decoration: const InputDecoration(hintText: 'Search by student name or roll number...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
                  onChanged: (val) {
                    _searchQuery = val;
                    _fetchStudents();
                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<int?>(
                  initialValue: _filterCampusId,
                  decoration: const InputDecoration(labelText: 'Filter Campus', border: OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All Campuses')),
                    ...widget.campuses.map((c) => DropdownMenuItem(value: c['id'] as int, child: Text(c['campus_code']))),
                  ],
                  onChanged: (val) {
                    _filterCampusId = val;
                    _fetchStudents();
                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<int?>(
                  initialValue: _filterHostelId,
                  decoration: const InputDecoration(labelText: 'Filter Hostel', border: OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All Hostels')),
                    ...widget.hostels.map((h) => DropdownMenuItem(value: h['id'] as int, child: Text(h['hostel_name']))),
                  ],
                  onChanged: (val) {
                    _filterHostelId = val;
                    _fetchStudents();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Data Table
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _loadError != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.error_outline, color: Colors.red, size: 40),
                                const SizedBox(height: 10),
                                Text(_loadError!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  onPressed: _fetchStudents,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _students.isEmpty
                          ? const Center(child: Text('No students found.'))
                          : ListView.separated(
                          itemCount: _students.length,
                          separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          itemBuilder: (context, index) {
                            final s = _students[index];
                            final isActive = s['is_active'] == true;
                            final hasTemplate = s['has_face_template'] == true;
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFE2E8F0),
                                child: Icon(Icons.person, color: isActive ? const Color(0xFF2563EB) : Colors.grey),
                              ),
                                title: Row(
                                  children: [
                                    Text(s['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    const SizedBox(width: 8),
                                    if ((s['student_id'] ?? '').toString().isNotEmpty) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(4)),
                                        child: Text(s['student_id'].toString(), style: const TextStyle(fontSize: 11, color: Color(0xFF047857), fontWeight: FontWeight.w600)),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(4)),
                                      child: Text(s['roll_number'] ?? '', style: const TextStyle(fontSize: 12, color: Color(0xFF1D4ED8), fontWeight: FontWeight.w600)),
                                    ),
                                    const SizedBox(width: 8),
                                    if (hasTemplate)
                                      const Tooltip(message: 'Biometric Face Template Registered', child: Icon(Icons.face, size: 18, color: Colors.green)),
                                  ],
                                ),
                                subtitle: Text('${s['campus_code'] ?? 'HIT'} • Hostel ${s['hostel_code'] ?? 'A'}${(s['room_number'] ?? '').toString().isNotEmpty ? ' • Room ${s['room_number']}' : ''} • ${s['department'] ?? ''} • ${s['academic_year'] ?? ''}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      tooltip: 'Edit Student Information',
                                      onPressed: () => _showEditStudentDialog(s),
                                    ),
                                    TextButton.icon(
                                      icon: Icon(isActive ? Icons.check_circle : Icons.cancel, color: isActive ? Colors.green : Colors.red, size: 18),
                                      label: Text(isActive ? 'Active' : 'Deactivated', style: TextStyle(color: isActive ? Colors.green : Colors.red)),
                                      onPressed: () => _toggleStatus(s['student_uuid'], isActive),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                      tooltip: 'Delete Student',
                                      onPressed: () => _confirmAndDeleteStudent(s),
                                    ),
                                  ],
                                ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// MODULE 4: FACE REGISTRATION / RE-REGISTRATION
// =========================================================================
class _FaceRegistrationDesktopView extends StatefulWidget {
  final List<Map<String, dynamic>> campuses;
  final List<Map<String, dynamic>> hostels;
  final bool initialOnlyNeedsReenrollment;

  const _FaceRegistrationDesktopView({
    required this.campuses,
    required this.hostels,
    this.initialOnlyNeedsReenrollment = false,
  });

  @override
  State<_FaceRegistrationDesktopView> createState() => _FaceRegistrationDesktopViewState();
}

class _FaceRegistrationDesktopViewState extends State<_FaceRegistrationDesktopView> {
  List<Map<String, dynamic>> _students = [];
  Map<String, dynamic>? _selectedStudent;
  CameraController? _cameraController;
  face_tflite.FaceDetector? _faceDetector;
  bool _isDetecting = false;
  int _faceCount = 0;
  String _status = 'Select a student to capture face';
  bool _isCapturing = false;

  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _filterCampus = 'ALL';
  String _filterDept = 'ALL';
  String _filterYear = 'ALL';
  bool _onlyNeedsReenrollment = false;
  Map<String, dynamic>? _reenrollmentSummary;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _onlyNeedsReenrollment = widget.initialOnlyNeedsReenrollment;
    _loadStudents();
    _initCamera();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _cameraController?.dispose();
    _faceDetector = null;
    super.dispose();
  }

  List<String> get _availableDepts {
    final set = <String>{};
    for (final s in _students) {
      final d = (s['department'] ?? '').toString().trim();
      if (d.isNotEmpty) set.add(d);
    }
    return set.toList()..sort();
  }

  List<String> get _availableYears {
    final set = <String>{};
    for (final s in _students) {
      final y = (s['academic_year'] ?? (s['year'] != null ? 'Year ${s['year']}' : '')).toString().trim();
      if (y.isNotEmpty) set.add(y);
    }
    return set.toList()..sort();
  }

  List<Map<String, dynamic>> get _filteredStudents {
    final q = _searchQuery.trim().toLowerCase();
    return _students.where((st) {
      if (_onlyNeedsReenrollment) {
        final needs = st['needs_arcface_reenrollment'] == true ||
            (st['has_arcface_template'] != true && st['has_face_template'] != true);
        if (!needs) return false;
      }
      if (_filterCampus != 'ALL') {
        final campus = (st['campus_code'] ?? st['college'] ?? '').toString();
        if (campus != _filterCampus) return false;
      }
      if (_filterDept != 'ALL') {
        final dept = (st['department'] ?? '').toString().trim();
        if (dept != _filterDept) return false;
      }
      if (_filterYear != 'ALL') {
        final yr = (st['academic_year'] ?? (st['year'] != null ? 'Year ${st['year']}' : '')).toString().trim();
        if (yr != _filterYear) return false;
      }
      if (q.isNotEmpty) {
        final name = (st['name'] ?? '').toString().toLowerCase();
        final roll = (st['roll_number'] ?? '').toString().toLowerCase();
        final sid = (st['student_id'] ?? '').toString().toLowerCase();
        if (!name.contains(q) && !roll.contains(q) && !sid.contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Future<void> _loadStudents() async {
    try {
      final list = await ApiService.getAllStudentsPaged();
      Map<String, dynamic>? reenroll;
      try {
        reenroll = await ApiService.getStudentsNeedingReenrollment();
      } catch (_) {}
      if (mounted) {
        setState(() {
          _students = list;
          _reenrollmentSummary = reenroll;
          _loadError = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadError = e.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      final camera = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.front, orElse: () => cameras.first);
      final controller = CameraController(camera, ResolutionPreset.medium, enableAudio: false);
      _cameraController = controller;

      _faceDetector = await face_tflite.FaceDetector.create(model: face_tflite.FaceDetectionModel.frontCamera, minFaceSize: 0.12);
      await controller.initialize();
      if (!mounted) return;

      setState(() => _status = 'Camera active. Select a student.');
      await controller.startImageStream(_processFrame);
    } catch (_) {}
  }

  Future<void> _processFrame(CameraImage image) async {
    if (_isDetecting || _faceDetector == null) return;
    _isDetecting = true;

    try {
      final faces = await _faceDetector!.detectFacesFromCameraImage(image, mode: face_tflite.FaceDetectionMode.fast, maxDim: 640);
      if (!mounted) return;
      setState(() {
        _faceCount = faces.length;
        if (_selectedStudent != null) {
          if (faces.isEmpty) {
            _status = 'No face detected';
          } else if (faces.length == 1) {
            _status = 'Face detected – Ready to register for ${_selectedStudent!['name']}';
          } else {
            _status = '${faces.length} faces detected – Only 1 student allowed';
          }
        }
      });
    } catch (_) {
    } finally {
      _isDetecting = false;
    }
  }

  Future<void> _captureFace() async {
    if (_isCapturing ||
        _selectedStudent == null ||
        _faceCount != 1 ||
        _cameraController == null ||
        _faceDetector == null) {
      return;
    }
    setState(() {
      _isCapturing = true;
      _status = 'Generating MobileFaceNet embedding...';
    });

    FaceEmbeddingService? embeddingService;
    try {
      if (_cameraController!.value.isStreamingImages) {
        await _cameraController!.stopImageStream();
      }

      embeddingService = FaceEmbeddingService();
      final templates = await _captureArcFaceTemplateBatch(
        cameraController: _cameraController!,
        detector: _faceDetector!,
        embeddingService: embeddingService,
        onStatus: (msg) {
          if (mounted) setState(() => _status = msg);
        },
      );

      final uuid = _selectedStudent!['student_uuid']?.toString() ?? '';
      await _verifyDuplicatesAndSaveTemplates(uuid: uuid, templates: templates);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    } finally {
      embeddingService?.close();
      if (_cameraController != null && _cameraController!.value.isInitialized && !_cameraController!.value.isStreamingImages) {
        try {
          await _cameraController!.startImageStream(_processFrame);
        } catch (_) {}
      }
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _verifyDuplicatesAndSaveTemplates({
    required String uuid,
    required List<List<double>> templates,
  }) async {
    if (mounted) setState(() => _status = 'Checking for similar faces in database...');
    final dupCheck = await ApiService.checkFaceDuplicate(
      templates: templates,
      excludeStudentUuid: uuid,
    );
    final matches = (dupCheck['matches'] as List?) ?? [];
    if (dupCheck['has_match'] == true && matches.isNotEmpty) {
      if (!mounted) return;
      final item = Map<String, dynamic>.from(matches.first as Map);
      final sim = ((item['similarity'] as num?)?.toDouble() ?? 0.0) * 100;
      final proceed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Similar Face Found on Another Student'),
          content: Text(
            'Captured face closely matches ${item['name']} (${item['roll_number']}, '
            'Similarity ${sim.toStringAsFixed(1)}%). Saving anyway may cause recognition mix-ups.',
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save Anyway'),
            ),
          ],
        ),
      );
      if (proceed != true) {
        if (mounted) setState(() => _status = 'Cancelled duplicate face update.');
        return;
      }
    }

    await ApiService.saveFaceTemplatesBatch(
      studentUuid: uuid,
      templates: templates,
    );

    if (!mounted) return;
    _selectedStudent!['has_face_template'] = true;
    _selectedStudent!['has_arcface_template'] = true;
    _selectedStudent!['needs_arcface_reenrollment'] = false;
    await _loadStudents();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${templates.length} ArcFace templates registered for ${_selectedStudent!['name']}!'),
        backgroundColor: Colors.green,
      ),
    );
    setState(() => _status = '${templates.length} ArcFace templates registered successfully!');
  }

  Future<void> _enrollFromPhotoFiles() async {
    if (_selectedStudent == null || _isCapturing) return;
    final picked = await FilePicker.pickFiles(
      type: FileType.image,
      dialogTitle: 'Select a consented clear photo for ${_selectedStudent!['name']}',
    );
    if (picked.isEmpty) return;

    setState(() {
      _isCapturing = true;
      _status = 'Validating selected photo files with ArcFace pipeline...';
    });

    FaceEmbeddingService? embeddingService;
    face_tflite.FaceDetector? activeDetector = _faceDetector;
    bool ownsDetector = false;
    try {
      embeddingService = FaceEmbeddingService();
      await embeddingService.loadArcFaceModel();
      if (activeDetector == null || !activeDetector.isReady) {
        activeDetector = await face_tflite.FaceDetector.create(
          model: face_tflite.FaceDetectionModel.frontCamera,
          minFaceSize: 0.12,
        );
        ownsDetector = true;
      }

      final collected = <List<double>>[];
      String lastReason = 'No usable face found in selected photos.';
      for (final file in picked.take(5)) {
        if (file.path == null) continue;
        final rawBytes = await File(file.path!).readAsBytes();
        if (rawBytes.isEmpty) {
          FacePreprocessor.logCaptureDiagnostics(
            stage: 'adminPhotoEnrolment',
            filePath: file.path,
            bytes: rawBytes,
            note: 'empty-file',
          );
          lastReason = '${file.name} is empty.';
          continue;
        }
        final canonical = FacePreprocessor.canonicalizeImageBytes(
          rawBytes,
          sourceLabel: 'adminPhotoEnrolment',
          filePath: file.path,
        );
        if (canonical == null || canonical.canonicalBytes.isEmpty) {
          lastReason = 'Unable to decode ${file.name}.';
          continue;
        }
        final extraction = await embeddingService.processCanonicalFrame(
          canonical,
          detector: activeDetector,
          checkSingleFrameSpoof: false,
          sourceLabel: 'adminPhotoEnrolment',
        );
        if (!extraction.ok || extraction.frame == null) {
          lastReason = '${file.name}: ${extraction.failureReason ?? 'Quality check failed'}';
          continue;
        }
        collected.add(extraction.frame!.embedding);
      }

      if (collected.isEmpty) {
        throw Exception(lastReason);
      }

      final uuid = _selectedStudent!['student_uuid']?.toString() ?? '';
      await _verifyDuplicatesAndSaveTemplates(uuid: uuid, templates: collected);
    } catch (e) {
      if (mounted) {
        setState(() => _status = 'Photo enrolment failed: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Photo enrolment failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      embeddingService?.close();
      if (ownsDetector) activeDetector?.dispose();
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Face Template Registration & Update', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 4),
          const Text('Enroll or re-enroll students using quality-checked ArcFace 128-d templates (legacy 192-d records are preserved).', style: TextStyle(color: Color(0xFF64748B))),
          if (_reenrollmentSummary != null && (_reenrollmentSummary!['needs_reenrollment_count'] as int? ?? 0) > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.shade300),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.orange.shade900),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${_reenrollmentSummary!['needs_reenrollment_count']} active students need ArcFace re-enrolment '
                      '(${_reenrollmentSummary!['legacy_only_count']} legacy 192-d only, '
                      '${_reenrollmentSummary!['no_template_count']} no face template).',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                  FilterChip(
                    label: const Text('Show Needs Re-enrol'),
                    selected: _onlyNeedsReenrollment,
                    onSelected: (v) => setState(() => _onlyNeedsReenrollment = v),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Expanded(
            child: Row(
              children: [
                // Student Picker
                Expanded(
                  flex: 4,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFCBD5E1))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Select Student', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(
                              '${_filteredStudents.length} / ${_students.length}',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _searchCtrl,
                          decoration: InputDecoration(
                            hintText: 'Search by Roll No, Name, or ID...',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onChanged: (v) => setState(() => _searchQuery = v),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _filterCampus,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Campus',
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  border: OutlineInputBorder(),
                                ),
                                items: [
                                  const DropdownMenuItem(value: 'ALL', child: Text('All')),
                                  ...widget.campuses.map((c) {
                                    final code = (c['campus_code'] ?? '').toString();
                                    return DropdownMenuItem(value: code, child: Text(code));
                                  }),
                                ],
                                onChanged: (v) => setState(() => _filterCampus = v ?? 'ALL'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _availableDepts.contains(_filterDept) ? _filterDept : 'ALL',
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Dept',
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  border: OutlineInputBorder(),
                                ),
                                items: [
                                  const DropdownMenuItem(value: 'ALL', child: Text('All')),
                                  ..._availableDepts.map((d) => DropdownMenuItem(value: d, child: Text(d, overflow: TextOverflow.ellipsis))),
                                ],
                                onChanged: (v) => setState(() => _filterDept = v ?? 'ALL'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _availableYears.contains(_filterYear) ? _filterYear : 'ALL',
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Year',
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  border: OutlineInputBorder(),
                                ),
                                items: [
                                  const DropdownMenuItem(value: 'ALL', child: Text('All')),
                                  ..._availableYears.map((y) => DropdownMenuItem(value: y, child: Text(y, overflow: TextOverflow.ellipsis))),
                                ],
                                onChanged: (v) => setState(() => _filterYear = v ?? 'ALL'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilterChip(
                            label: const Text('Needs ArcFace Re-enrolment Only'),
                            selected: _onlyNeedsReenrollment,
                            onSelected: (v) => setState(() => _onlyNeedsReenrollment = v),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: _loadError != null
                              ? Center(
                                  child: Text(
                                    'Failed to load students: $_loadError',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                )
                              : _filteredStudents.isEmpty
                              ? const Center(child: Text('No students match the search/filters.', style: TextStyle(color: Color(0xFF64748B))))
                              : ListView.builder(
                            itemCount: _filteredStudents.length,
                            itemBuilder: (_, i) {
                              final st = _filteredStudents[i];
                              final isSel = _selectedStudent?['student_uuid'] == st['student_uuid'];
                              final hasArcFace = st['has_arcface_template'] == true ||
                                  (st['has_face_template'] == true && st['needs_arcface_reenrollment'] != true);
                              final hasLegacy = st['has_legacy_template'] == true;
                              final campus = (st['campus_code'] ?? st['college'] ?? '').toString();
                              final dept = (st['department'] ?? '').toString();
                              final yr = (st['academic_year'] ?? (st['year'] != null ? 'Year ${st['year']}' : '')).toString();
                              final badgeText = hasArcFace
                                  ? 'ArcFace Ready'
                                  : (hasLegacy ? 'Re-enrol (192-d)' : 'Needs Face');
                              final badgeBg = hasArcFace
                                  ? Colors.green.shade50
                                  : (hasLegacy ? Colors.amber.shade50 : Colors.orange.shade50);
                              final badgeFg = hasArcFace
                                  ? Colors.green.shade800
                                  : (hasLegacy ? Colors.amber.shade900 : Colors.orange.shade900);
                              return ListTile(
                                selected: isSel,
                                selectedTileColor: Colors.blue.shade50,
                                leading: CircleAvatar(
                                  backgroundColor: hasArcFace ? Colors.green.shade100 : Colors.orange.shade100,
                                  child: Icon(hasArcFace ? Icons.face : Icons.person_outline, color: hasArcFace ? Colors.green.shade800 : Colors.orange.shade800),
                                ),
                                title: Text(st['name'] ?? ''),
                                subtitle: Text('${(st['student_id'] ?? '').toString().isNotEmpty ? '${st['student_id']} • ' : ''}Roll: ${st['roll_number']} • $campus • $dept • $yr • Hostel ${st['hostel_code']}${(st['room_number'] ?? '').toString().isNotEmpty ? ' • Room ${st['room_number']}' : ''}'),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: badgeBg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    badgeText,
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: badgeFg),
                                  ),
                                ),
                                onTap: () => setState(() => _selectedStudent = st),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 20),

                // Camera Preview & Register
                Expanded(
                  flex: 6,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFCBD5E1))),
                    child: Column(
                      children: [
                        Container(
                          height: 360,
                          width: double.infinity,
                          decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12)),
                          clipBehavior: Clip.antiAlias,
                          child: (_cameraController != null && _cameraController!.value.isInitialized)
                              ? CameraPreview(_cameraController!)
                              : Center(child: Text(_status, style: const TextStyle(color: Colors.white70))),
                        ),
                        const SizedBox(height: 16),
                        Text(_status, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.camera),
                                  label: Text(_isCapturing ? 'Processing...' : 'Capture Live (5 Frames)'),
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                                  onPressed: (_selectedStudent == null || _faceCount != 1 || _isCapturing) ? null : _captureFace,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: OutlinedButton.icon(
                                  icon: const Icon(Icons.upload_file),
                                  label: const Text('Upload Consented Photo(s)'),
                                  onPressed: (_selectedStudent == null || _isCapturing) ? null : _enrollFromPhotoFiles,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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
}

// =========================================================================
// MODULE 5: ATTENDANCE RECORDS (LIVE LOGS)
// =========================================================================
class _AttendanceRecordsDesktopView extends StatefulWidget {
  final List<Map<String, dynamic>> campuses;
  final List<Map<String, dynamic>> hostels;

  const _AttendanceRecordsDesktopView({required this.campuses, required this.hostels});

  @override
  State<_AttendanceRecordsDesktopView> createState() => _AttendanceRecordsDesktopViewState();
}

class _AttendanceRecordsDesktopViewState extends State<_AttendanceRecordsDesktopView> {
  List<Map<String, dynamic>> _logs = [];
  bool _isLoading = true;
  String _selectedMeal = 'All';

  @override
  void initState() {
    super.initState();
    _fetchAttendance();
  }

  Future<void> _fetchAttendance() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getAttendance(meal: _selectedMeal == 'All' ? null : _selectedMeal);
      if (mounted) setState(() => _logs = list);
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Meal Attendance Live Logs', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              ElevatedButton.icon(icon: const Icon(Icons.refresh, size: 18), label: const Text('Refresh'), onPressed: _fetchAttendance),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: ['All', 'Breakfast', 'Lunch', 'Snacks', 'Dinner'].map((meal) {
              final isSel = _selectedMeal == meal;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(meal),
                  selected: isSel,
                  onSelected: (_) {
                    setState(() => _selectedMeal = meal);
                    _fetchAttendance();
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _logs.isEmpty
                      ? const Center(child: Text('No attendance logs found.'))
                      : ListView.separated(
                          itemCount: _logs.length,
                          separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          itemBuilder: (context, index) {
                            final log = _logs[index];
                            final score = log['match_score'];
                            return ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
                                child: const Icon(Icons.restaurant, color: Colors.blue),
                              ),
                              title: Text('${log['name']} (${log['roll_number']})', style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${log['meal']} • ${log['date']} • ${log['campus_code']} • Hostel ${log['hostel_code']} • Method: ${log['verification_method']}'),
                              trailing: Text(score != null ? 'Match: ${(score * 100).toStringAsFixed(1)}%' : 'Manual', style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// MODULE 6: DAILY REPORTS
// =========================================================================
class _DailyReportDesktopView extends StatefulWidget {
  const _DailyReportDesktopView();

  @override
  State<_DailyReportDesktopView> createState() => _DailyReportDesktopViewState();
}

class _DailyReportDesktopViewState extends State<_DailyReportDesktopView> {
  Map<String, dynamic> _data = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.getDailyReport(DateTime.now());
      if (mounted) setState(() => _data = res);
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Daily Attendance & Consumption Report', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 16),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFCBD5E1))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Report Date: ${_data['date']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 12),
                      Text('Total Registered Students: ${_data['total_registered_students'] ?? 0}'),
                      Text('Total Meals Consumed: ${_data['total_meals_consumed'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)),
                      const SizedBox(height: 16),
                      const Text('Meal Breakdown:', style: TextStyle(fontWeight: FontWeight.bold)),
                      ...((_data['meal_counts'] as Map?)?.entries ?? []).map((e) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [Text(e.key.toString()), Text('${e.value} meals', style: const TextStyle(fontWeight: FontWeight.bold))],
                            ),
                          )),
                    ],
                  ),
                ),
        ],
      ),
    );
  }
}

// =========================================================================
// MODULE 7: WEEKLY REPORTS
// =========================================================================
class _WeeklyReportDesktopView extends StatefulWidget {
  const _WeeklyReportDesktopView();

  @override
  State<_WeeklyReportDesktopView> createState() => _WeeklyReportDesktopViewState();
}

class _WeeklyReportDesktopViewState extends State<_WeeklyReportDesktopView> {
  Map<String, dynamic> _data = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.getWeeklyReport();
      if (mounted) setState(() => _data = res);
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Weekly Food Consumption Report', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 16),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFCBD5E1))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Period: ${_data['start_date']} to ${_data['end_date']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 12),
                      Text('Total Weekly Meals: ${_data['total_weekly_meals'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)),
                      const SizedBox(height: 16),
                      const Text('Campus Consumption:', style: TextStyle(fontWeight: FontWeight.bold)),
                      ...((_data['campus_comparison'] as Map?)?.entries ?? []).map((e) => Text('${e.key}: ${e.value} meals')),
                    ],
                  ),
                ),
        ],
      ),
    );
  }
}

// =========================================================================
// MODULE 8: MONTHLY REPORTS
// =========================================================================
class _MonthlyReportDesktopView extends StatefulWidget {
  const _MonthlyReportDesktopView();

  @override
  State<_MonthlyReportDesktopView> createState() => _MonthlyReportDesktopViewState();
}

class _MonthlyReportDesktopViewState extends State<_MonthlyReportDesktopView> {
  Map<String, dynamic> _data = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final now = DateTime.now();
      final res = await ApiService.getMonthlyReport(now.year, now.month);
      if (mounted) setState(() => _data = res);
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Monthly Food Consumption Report', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 16),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFCBD5E1))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Month: ${_data['year']}-${_data['month']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 12),
                      Text('Total Monthly Meals: ${_data['total_monthly_meals'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue)),
                      const SizedBox(height: 16),
                      const Text('Hostel Consumption Breakdown:', style: TextStyle(fontWeight: FontWeight.bold)),
                      ...((_data['hostel_comparison'] as Map?)?.entries ?? []).map((e) => Text('${e.key}: ${e.value} meals')),
                    ],
                  ),
                ),
        ],
      ),
    );
  }
}

// =========================================================================
// MODULE 9: CAMPUS ANALYTICS (HIT VS HICET)
// =========================================================================
class _CampusAnalyticsDesktopView extends StatefulWidget {
  const _CampusAnalyticsDesktopView();

  @override
  State<_CampusAnalyticsDesktopView> createState() => _CampusAnalyticsDesktopViewState();
}

class _CampusAnalyticsDesktopViewState extends State<_CampusAnalyticsDesktopView> {
  Map<String, dynamic> _data = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.getCampusAnalytics();
      if (mounted) setState(() => _data = res);
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final hit = _data['HIT'] as Map<String, dynamic>? ?? {};
    final hicet = _data['HICET'] as Map<String, dynamic>? ?? {};

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Campus Consumption Analytics (HIT vs HICET)', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 20),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Row(
                  children: [
                    Expanded(child: _campusCard('HIT – Hindusthan Institute of Technology', hit, Colors.blue)),
                    const SizedBox(width: 20),
                    Expanded(child: _campusCard('HICET – Hindusthan College of Engineering and Technology', hicet, Colors.teal)),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _campusCard(String title, Map<String, dynamic> stats, Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 20),
          _statRow('Enrolled Students', '${stats['enrolled_students'] ?? 0}'),
          _statRow("Today's Meals", '${stats['today_meals'] ?? 0}'),
          _statRow('This Month Meals', '${stats['month_meals'] ?? 0}'),
          _statRow('All-Time Meals', '${stats['total_meals'] ?? 0}'),
        ],
      ),
    );
  }

  Widget _statRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))],
      ),
    );
  }
}

// =========================================================================
// MODULE 10: HOSTEL ANALYTICS (HOSTELS A - E)
// =========================================================================
class _HostelAnalyticsDesktopView extends StatefulWidget {
  const _HostelAnalyticsDesktopView();

  @override
  State<_HostelAnalyticsDesktopView> createState() => _HostelAnalyticsDesktopViewState();
}

class _HostelAnalyticsDesktopViewState extends State<_HostelAnalyticsDesktopView> {
  Map<String, dynamic> _data = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.getHostelAnalytics();
      if (mounted) setState(() => _data = res);
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Shared Hostels Analytics', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 8),
          const Text('Both HIT and HICET students are co-located across these 9 common hostels.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    children: _data.entries.map((e) {
                      final h = e.value as Map<String, dynamic>;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(e.key, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                                const SizedBox(height: 6),
                                Text('Total Students: ${h['enrolled_students']} (HIT: ${h['hit_students']} • HICET: ${h['hicet_students']})'),
                              ],
                            ),
                            Text("Today's Meals: ${h['today_meals']}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// MODULE 11: EXCEL DOWNLOADS (19 WORKBOOKS)
// =========================================================================
class _ExcelDownloadsDesktopView extends StatefulWidget {
  const _ExcelDownloadsDesktopView();

  @override
  State<_ExcelDownloadsDesktopView> createState() => _ExcelDownloadsDesktopViewState();
}

class _ExcelDownloadsDesktopViewState extends State<_ExcelDownloadsDesktopView> {
  String? _downloadStatus;

  Future<void> _download(String endpoint, String filename) async {
    setState(() => _downloadStatus = 'Generating and downloading $filename...');
    try {
      final path = await ApiService.downloadExcelReport(endpoint: endpoint, defaultFilename: filename);
      if (mounted) setState(() => _downloadStatus = 'Saved successfully to: $path');
    } catch (e) {
      if (mounted) setState(() => _downloadStatus = 'Download failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Excel Reports & Downloads Hub', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 6),
          const Text('Download official formatted multi-worksheet Excel workbooks directly from the central database.', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),

          if (_downloadStatus != null)
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.shade200)),
              child: Row(
                children: [
                  const Icon(Icons.info, color: Colors.blue),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_downloadStatus!, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
                ],
              ),
            ),

          // Master Consolidated Workbook
          _exportCategory(
            title: 'Master Consolidated Report',
            description: 'Comprehensive multi-worksheet workbook containing Student Master, HIT, HICET, Hostels A-E, Attendance Logs & Executive Analytics.',
            action: ElevatedButton.icon(
              icon: const Icon(Icons.download),
              label: const Text('Download Master Consolidated Workbook'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
              onPressed: () => _download('/admin/exports/consolidated', 'Hostel_Food_System_Consolidated.xlsx'),
            ),
          ),
          const SizedBox(height: 24),

          // Student Database Reports
          const Text('Student Database Exports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _exportButton('All Students Master', () => _download('/admin/exports/students', 'Students_Master.xlsx')),
              _exportButton('HIT Students List', () => _download('/admin/exports/students?campus=HIT', 'HIT_Students.xlsx')),
              _exportButton('HICET Students List', () => _download('/admin/exports/students?campus=HICET', 'HICET_Students.xlsx')),
              _exportButton('C1 Students', () => _download('/admin/exports/students?hostel=C1', 'C1_Students.xlsx')),
              _exportButton('C2 Students', () => _download('/admin/exports/students?hostel=C2', 'C2_Students.xlsx')),
              _exportButton('C3 Students', () => _download('/admin/exports/students?hostel=C3', 'C3_Students.xlsx')),
              _exportButton('Normal Students', () => _download('/admin/exports/students?hostel=NORMAL', 'Normal_Students.xlsx')),
              _exportButton('Deluxe Students', () => _download('/admin/exports/students?hostel=DELUXE', 'Deluxe_Students.xlsx')),
              _exportButton('Ultra Deluxe Students', () => _download('/admin/exports/students?hostel=ULTRA_DELUXE', 'Ultra_Deluxe_Students.xlsx')),
              _exportButton('Deeran Students', () => _download('/admin/exports/students?hostel=DEERAN', 'Deeran_Students.xlsx')),
              _exportButton('Naksathra Students', () => _download('/admin/exports/students?hostel=NAKSATHRA', 'Naksathra_Students.xlsx')),
              _exportButton('Jansi Students', () => _download('/admin/exports/students?hostel=JANSI', 'Jansi_Students.xlsx')),
              _exportButton('Outside Hostel Students', () => _download('/admin/exports/students?hostel=OUTSIDE_HOSTEL', 'Outside_Hostel_Students.xlsx')),
            ],
          ),
          const SizedBox(height: 24),

          // Attendance & Consumption Reports
          const Text('Attendance & Consumption Exports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _exportButton('Daily Attendance (Today)', () => _download('/admin/exports/daily', 'Daily_Attendance.xlsx')),
              _exportButton('Weekly Consumption Report', () => _download('/admin/exports/weekly', 'Weekly_Consumption.xlsx')),
              _exportButton('Monthly Consumption Report', () => _download('/admin/exports/monthly', 'Monthly_Consumption.xlsx')),
              _exportButton('Breakfast Attendance', () => _download('/admin/exports/attendance?meal=Breakfast', 'Breakfast_Attendance.xlsx')),
              _exportButton('Lunch Attendance', () => _download('/admin/exports/attendance?meal=Lunch', 'Lunch_Attendance.xlsx')),
              _exportButton('Snacks Attendance', () => _download('/admin/exports/attendance?meal=Snacks', 'Snacks_Attendance.xlsx')),
              _exportButton('Dinner Attendance', () => _download('/admin/exports/attendance?meal=Dinner', 'Dinner_Attendance.xlsx')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _exportCategory({required String title, required String description, required Widget action}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          action,
        ],
      ),
    );
  }

  Widget _exportButton(String label, VoidCallback onTap) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.table_chart, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF1E293B), side: const BorderSide(color: Color(0xFFCBD5E1))),
      onPressed: onTap,
    );
  }
}

// =========================================================================
// MODULE 12: WARDEN MANAGEMENT
// =========================================================================
class _WardenManagementDesktopView extends StatefulWidget {
  final List<Map<String, dynamic>> hostels;

  const _WardenManagementDesktopView({required this.hostels});

  @override
  State<_WardenManagementDesktopView> createState() => _WardenManagementDesktopViewState();
}

class _WardenManagementDesktopViewState extends State<_WardenManagementDesktopView> {
  List<Map<String, dynamic>> _wardens = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.listWardens();
      if (mounted) setState(() => _wardens = res);
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  void _showAddWardenDialog() {
    final userCtrl = TextEditingController();
    final pwdCtrl = TextEditingController();
    int selectedHostelId = widget.hostels.isNotEmpty ? widget.hostels.first['id'] as int : 1;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Hostel Warden Account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: userCtrl, decoration: const InputDecoration(labelText: 'Username')),
            const SizedBox(height: 12),
            TextField(controller: pwdCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password (min 6 chars)')),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: selectedHostelId,
              decoration: const InputDecoration(labelText: 'Assigned Hostel'),
              items: widget.hostels.map((h) => DropdownMenuItem(value: h['id'] as int, child: Text(h['hostel_name']))).toList(),
              onChanged: (val) => selectedHostelId = val!,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                await ApiService.createWarden(
                  username: userCtrl.text.trim(),
                  password: pwdCtrl.text,
                  hostelId: selectedHostelId,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                _load();
              } catch (e) {
                if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Create Warden'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Warden Accounts & Permissions', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              ElevatedButton.icon(icon: const Icon(Icons.add), label: const Text('Add Warden'), onPressed: _showAddWardenDialog),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    itemCount: _wardens.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (_, i) {
                      final w = _wardens[i];
                      return ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.badge)),
                        title: Text(w['username'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Assigned to Hostel ID: ${w['hostel_id']} • Status: ${w['is_active'] ? "Active" : "Disabled"}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// MODULE 13: DEVICE SYNCHRONIZATION MONITOR
// =========================================================================
class _DeviceSyncDesktopView extends StatefulWidget {
  const _DeviceSyncDesktopView();

  @override
  State<_DeviceSyncDesktopView> createState() => _DeviceSyncDesktopViewState();
}

class _DeviceSyncDesktopViewState extends State<_DeviceSyncDesktopView> {
  List<Map<String, dynamic>> _devices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.listDevices();
      if (mounted) setState(() => _devices = res);
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Mobile Device Synchronization Monitor', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              ElevatedButton.icon(icon: const Icon(Icons.refresh, size: 18), label: const Text('Refresh'), onPressed: _load),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _devices.isEmpty
                    ? Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: const Center(child: Text('No active devices registered yet. Devices register on first sync.')),
                      )
                    : ListView.separated(
                        itemCount: _devices.length,
                        separatorBuilder: (context, index) => const Divider(),
                        itemBuilder: (_, i) {
                          final d = _devices[i];
                          return ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.phone_android)),
                            title: Text(d['device_name'] ?? 'Mobile Device', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('UUID: ${d['device_uuid']} • Last Sync: ${d['last_sync_at'] ?? "Never"}'),
                            trailing: Text(d['is_active'] ? 'Online / Active' : 'Offline', style: TextStyle(color: d['is_active'] ? Colors.green : Colors.grey, fontWeight: FontWeight.bold)),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// MODULE 14: AUDIT LOGS
// =========================================================================
class _AuditLogsDesktopView extends StatefulWidget {
  const _AuditLogsDesktopView();

  @override
  State<_AuditLogsDesktopView> createState() => _AuditLogsDesktopViewState();
}

class _AuditLogsDesktopViewState extends State<_AuditLogsDesktopView> {
  List<Map<String, dynamic>> _logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiService.listAuditLogs();
      if (mounted) setState(() => _logs = res);
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('System Audit & Security Logs', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
              ElevatedButton.icon(icon: const Icon(Icons.refresh, size: 18), label: const Text('Refresh'), onPressed: _load),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    itemCount: _logs.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (_, i) {
                      final l = _logs[i];
                      return ListTile(
                        leading: const Icon(Icons.security, color: Colors.blueGrey),
                        title: Text('${l['action']} (${l['entity_type']})', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${l['details'] ?? ''} \nTimestamp: ${l['timestamp']}'),
                        isThreeLine: true,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// =========================================================================
// MODULE 15: SETTINGS & SYSTEM CONFIGURATION
// =========================================================================
class _SettingsDesktopView extends StatefulWidget {
  final List<Map<String, dynamic>> campuses;
  final List<Map<String, dynamic>> hostels;

  const _SettingsDesktopView({required this.campuses, required this.hostels});

  @override
  State<_SettingsDesktopView> createState() => _SettingsDesktopViewState();
}

class _SettingsDesktopViewState extends State<_SettingsDesktopView> {
  Map<String, dynamic>? _biometricConfig;
  bool _loadingConfig = true;

  @override
  void initState() {
    super.initState();
    _loadBiometricConfig();
  }

  Future<void> _loadBiometricConfig() async {
    try {
      final cfg = await ApiService.getBiometricConfig();
      if (mounted) {
        setState(() {
          _biometricConfig = cfg;
          _loadingConfig = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingConfig = false);
    }
  }

  Future<void> _applyEvaluatedThresholds(EvaluationReport report) async {
    final rec = report.recommended;
    final verified = rec.verifiedThreshold;
    final single = verified + 0.04 > 0.95 ? 0.95 : verified + 0.04;
    final ambiguous = verified - 0.14 < 0.30 ? 0.30 : verified - 0.14;
    final notes =
        'Calibrated on ${report.genuineProbeCount} genuine + ${report.impostorProbeCount} impostor probes: '
        'FAR=${(rec.falseAcceptRate * 100).toStringAsFixed(2)}%, '
        'FRR=${(rec.falseRejectRate * 100).toStringAsFixed(2)}%';

    final updated = await ApiService.updateBiometricConfig({
      'verified_threshold': verified,
      'single_candidate_threshold': single,
      'ambiguous_floor': ambiguous,
      'min_margin': rec.minMargin,
      'required_consecutive_frames':
          (_biometricConfig?['required_consecutive_frames'] as num?)?.toInt() ?? 3,
      'min_sharpness_laplacian_var':
          (_biometricConfig?['min_sharpness_laplacian_var'] as num?)?.toDouble() ?? 18.0,
      'min_temporal_mad':
          (_biometricConfig?['min_temporal_mad'] as num?)?.toDouble() ?? 0.70,
      'max_glare_fraction':
          (_biometricConfig?['max_glare_fraction'] as num?)?.toDouble() ?? 0.18,
      'max_moire_ratio':
          (_biometricConfig?['max_moire_ratio'] as num?)?.toDouble() ?? 1.85,
      'calibrated_on_dataset': true,
      'calibration_notes': notes,
    });
    if (!mounted) return;
    setState(() => _biometricConfig = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Calibrated thresholds saved & will sync to all warden devices.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _runThresholdEvaluationDialog(BuildContext context) async {
    // ignore: deprecated_member_use
    final folder = await FilePicker.getDirectoryPath(
      dialogTitle: 'Select Consented Dataset Folder (contains enrolled/ & probes/)',
    );
    if (folder == null || !context.mounted) return;

    final embeddingService = FaceEmbeddingService();
    final detector = await face_tflite.FaceDetector.create(
      model: face_tflite.FaceDetectionModel.frontCamera,
      minFaceSize: 0.12,
    );
    try {
      final report = await FaceDatasetEvaluator.evaluateDirectory(
        datasetDir: Directory(folder),
        embeddingService: embeddingService,
        detector: detector,
      );
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Dataset Threshold Evaluation'),
          content: SizedBox(
            width: 600,
            child: SingleChildScrollView(
              child: SelectableText(
                report.formatSummary(),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.check),
              label: const Text('Apply Recommended Thresholds'),
              onPressed: () async {
                Navigator.of(ctx).pop();
                await _applyEvaluatedThresholds(report);
              },
            ),
          ],
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Evaluation failed: $e'), backgroundColor: Colors.red),
      );
    } finally {
      detector.dispose();
      embeddingService.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _biometricConfig;
    final calibrated = cfg?['calibrated_on_dataset'] == true;
    final thText = cfg != null
        ? '${calibrated ? "Calibrated" : "Provisional"} • '
          'Verified >= ${cfg['verified_threshold']}, '
          'Single >= ${cfg['single_candidate_threshold']}, '
          'Margin >= ${cfg['min_margin']}, '
          'Frames = ${cfg['required_consecutive_frames']}, '
          'Blur >= ${cfg['min_sharpness_laplacian_var']}'
          '${cfg['calibration_notes'] != null ? "\n${cfg['calibration_notes']}" : ""}'
        : (_loadingConfig
            ? 'Loading server biometric settings...'
            : 'Provisional strict threshold 0.83 (0.87 single-gallery), margin >= 0.10, 3 consecutive frames.');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('System Configuration & Operational Settings', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFCBD5E1))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Backend & API Settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.dns),
                  title: const Text('Active Central API URL'),
                  subtitle: Text(ApiService.baseUrl),
                ),
                const Divider(),
                const Text('Face Recognition Biometrics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const ListTile(
                  leading: Icon(Icons.model_training),
                  title: Text('Model Architecture'),
                  subtitle: Text('ArcFace-MobileFaceNet-v1 (TFLite) • 128-dimensional L2-normalized embeddings (identical Windows/Android preprocessing)'),
                ),
                ListTile(
                  leading: Icon(
                    calibrated ? Icons.verified : Icons.tune,
                    color: calibrated ? Colors.green.shade700 : Colors.orange.shade800,
                  ),
                  title: const Text('Active Recognition & Quality Thresholds (Synced to Devices)'),
                  subtitle: Text(thText),
                ),
                const ListTile(
                  leading: Icon(Icons.verified_user_outlined),
                  title: Text('RGB Liveness Limits'),
                  subtitle: Text(LivenessChecker.limitsExplanation),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.assessment_outlined),
                  label: const Text('Run Threshold Evaluation on Consented Photo Folder'),
                  onPressed: () => _runThresholdEvaluationDialog(context),
                ),
                const Divider(),
                const Text('Institutional Setup', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.school),
                  title: const Text('Campuses Managed'),
                  subtitle: Text(widget.campuses.map((c) => c['campus_code']).join(', ')),
                ),
                ListTile(
                  leading: const Icon(Icons.apartment),
                  title: const Text('Common Shared Hostels'),
                  subtitle: Text(widget.hostels.map((h) => h['hostel_name']).join(', ')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Captures [targetCount] quality-verified ArcFace 128-d embeddings using
/// identical canonical preprocessing, blur/dark/tilt/tiny/occlusion checks,
/// burst liveness, and intra-session consistency checks.
Future<List<List<double>>> _captureArcFaceTemplateBatch({
  required CameraController cameraController,
  required face_tflite.FaceDetector detector,
  required FaceEmbeddingService embeddingService,
  required void Function(String status) onStatus,
  int targetCount = 5,
}) async {
  await embeddingService.loadArcFaceModel();
  final collected = <List<double>>[];
  final livenessFeatures = <FrameLivenessFeatures>[];
  final maxAttempts = targetCount + 6;
  const int maxDecodeRetries = 4;
  int decodeErrors = 0;
  String lastFailure = 'Keep one unobstructed face centered and well-lit.';

  for (int attempt = 1;
      attempt <= maxAttempts && collected.length < targetCount;
      attempt++) {
    if (!cameraController.value.isInitialized ||
        cameraController.value.isTakingPicture) {
      await Future.delayed(const Duration(milliseconds: 120));
      continue;
    }
    onStatus(
      'Capturing ArcFace template ${collected.length + 1}/$targetCount '
      '(keep straight, blink/move slightly)...',
    );
    final photo = await cameraController.takePicture();
    final bytes = await photo.readAsBytes();
    if (bytes.isEmpty) {
      FacePreprocessor.logCaptureDiagnostics(
        stage: 'adminEnrolmentCapture',
        filePath: photo.path,
        bytes: bytes,
        note: 'empty-captured-photo',
      );
      decodeErrors++;
      lastFailure = 'Camera frame was empty — retrying ($decodeErrors/$maxDecodeRetries)...';
      onStatus(lastFailure);
      if (decodeErrors >= maxDecodeRetries) {
        throw Exception('Camera produced empty frames after $decodeErrors retries.');
      }
      await Future.delayed(const Duration(milliseconds: 220));
      continue;
    }
    final canonical = FacePreprocessor.canonicalizeImageBytes(
      bytes,
      sourceLabel: 'adminEnrolmentCapture',
      filePath: photo.path,
    );
    if (canonical == null || canonical.canonicalBytes.isEmpty) {
      decodeErrors++;
      lastFailure =
          'Unable to decode camera frame — retrying ($decodeErrors/$maxDecodeRetries)...';
      onStatus(lastFailure);
      if (decodeErrors >= maxDecodeRetries) {
        throw Exception('Camera frame could not be decoded after $decodeErrors retries.');
      }
      await Future.delayed(const Duration(milliseconds: 220));
      continue;
    }

    final extraction = await embeddingService.processCanonicalFrame(
      canonical,
      detector: detector,
      sourceLabel: 'adminEnrolmentCapture',
    );
    if (extraction.isDecodeError) {
      decodeErrors++;
      lastFailure =
          'Camera frame could not be read — retrying ($decodeErrors/$maxDecodeRetries)...';
      onStatus(lastFailure);
      if (decodeErrors >= maxDecodeRetries) {
        throw Exception('Camera frame could not be decoded after $decodeErrors retries.');
      }
      await Future.delayed(const Duration(milliseconds: 220));
      continue;
    }
    decodeErrors = 0;
    if (!extraction.ok || extraction.frame == null) {
      lastFailure = extraction.failureReason ?? 'Face quality check failed.';
      onStatus(lastFailure);
      await Future.delayed(const Duration(milliseconds: 220));
      continue;
    }

    final frame = extraction.frame!;
    // Reject outlier frames that diverge too far from earlier frames in same capture session
    if (collected.isNotEmpty) {
      final minSim = collected
          .map((prev) => embeddingService.cosineSimilarity(prev, frame.embedding))
          .reduce((a, b) => a < b ? a : b);
      if (minSim < FaceMatchConfig.productionDefault.enrolmentMinIntraSimilarity) {
        lastFailure =
            'Inconsistent frames during capture (similarity ${(minSim * 100).toStringAsFixed(1)}%). Hold steady and retry.';
        onStatus(lastFailure);
        await Future.delayed(const Duration(milliseconds: 220));
        continue;
      }
    }

    collected.add(frame.embedding);
    livenessFeatures.add(frame.livenessFeatures);
    if (collected.length < targetCount) {
      await Future.delayed(const Duration(milliseconds: 220));
    }
  }

  if (collected.length < targetCount) {
    throw Exception(
      'Captured only ${collected.length}/$targetCount quality-verified frames. '
      'Last issue: $lastFailure',
    );
  }

  final livenessRes = LivenessChecker.verifyBurstLiveness(livenessFeatures);
  if (!livenessRes.isLive) {
    throw Exception('Enrolment liveness check failed: ${livenessRes.reason}');
  }
  return collected;
}
