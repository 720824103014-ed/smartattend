import 'package:camera/camera.dart';
import 'package:face_detection_tflite/face_detection_tflite.dart' as face_tflite;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../face_embedding_service.dart';
import '../services/api_service.dart';
import 'admin_room_attendance_view.dart';
import 'login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedNavIndex = 0;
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
        return _FaceRegistrationDesktopView(campuses: _campuses, hostels: _hostels);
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
      _cameraStatus = 'Capturing face template...';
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
  String _searchQuery = '';
  int? _filterCampusId;
  int? _filterHostelId;

  @override
  void initState() {
    super.initState();
    _fetchStudents();
  }

  Future<void> _fetchStudents() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getStudents(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        campusId: _filterCampusId,
        hostelId: _filterHostelId,
      );
      if (mounted) setState(() => _students = list);
    } catch (_) {}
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

  const _FaceRegistrationDesktopView({required this.campuses, required this.hostels});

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

  @override
  void initState() {
    super.initState();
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
      final list = await ApiService.getStudents();
      if (mounted) setState(() => _students = list);
    } catch (_) {}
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
    if (_selectedStudent == null || _faceCount != 1 || _cameraController == null) return;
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

      final uuid = _selectedStudent!['student_uuid'];
      await ApiService.saveFaceTemplatesBatch(
        studentUuid: uuid,
        templates: templates,
      );

      if (!mounted) return;
      _selectedStudent!['has_face_template'] = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${templates.length} ArcFace templates registered for ${_selectedStudent!['name']}!'),
          backgroundColor: Colors.green,
        ),
      );
      setState(() => _status = '${templates.length} ArcFace templates registered successfully!');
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Face Template Registration & Update', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 4),
          const Text('Re-capture or enroll face biometrics for existing students.', style: TextStyle(color: Color(0xFF64748B))),
          const SizedBox(height: 20),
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
                        const SizedBox(height: 10),
                        Expanded(
                          child: _filteredStudents.isEmpty
                              ? const Center(child: Text('No students match the search/filters.', style: TextStyle(color: Color(0xFF64748B))))
                              : ListView.builder(
                            itemCount: _filteredStudents.length,
                            itemBuilder: (_, i) {
                              final st = _filteredStudents[i];
                              final isSel = _selectedStudent?['student_uuid'] == st['student_uuid'];
                              final hasFace = st['has_face_template'] == true;
                              final campus = (st['campus_code'] ?? st['college'] ?? '').toString();
                              final dept = (st['department'] ?? '').toString();
                              final yr = (st['academic_year'] ?? (st['year'] != null ? 'Year ${st['year']}' : '')).toString();
                              return ListTile(
                                selected: isSel,
                                selectedTileColor: Colors.blue.shade50,
                                leading: CircleAvatar(
                                  backgroundColor: hasFace ? Colors.green.shade100 : Colors.orange.shade100,
                                  child: Icon(hasFace ? Icons.face : Icons.person_outline, color: hasFace ? Colors.green.shade800 : Colors.orange.shade800),
                                ),
                                title: Text(st['name'] ?? ''),
                                subtitle: Text('${(st['student_id'] ?? '').toString().isNotEmpty ? '${st['student_id']} • ' : ''}Roll: ${st['roll_number']} • $campus • $dept • $yr • Hostel ${st['hostel_code']}${(st['room_number'] ?? '').toString().isNotEmpty ? ' • Room ${st['room_number']}' : ''}'),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: hasFace ? Colors.green.shade50 : Colors.orange.shade50,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    hasFace ? 'Face Ready' : 'Needs Face',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: hasFace ? Colors.green.shade800 : Colors.orange.shade900),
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
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.camera),
                            label: Text(_isCapturing ? 'Processing...' : 'Capture & Update Template'),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
                            onPressed: (_selectedStudent == null || _faceCount != 1 || _isCapturing) ? null : _captureFace,
                          ),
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
class _SettingsDesktopView extends StatelessWidget {
  final List<Map<String, dynamic>> campuses;
  final List<Map<String, dynamic>> hostels;

  const _SettingsDesktopView({required this.campuses, required this.hostels});

  @override
  Widget build(BuildContext context) {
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
                  subtitle: Text('MobileFaceNet (TFLite) • 192-dimensional L2-normalized embeddings'),
                ),
                const ListTile(
                  leading: Icon(Icons.tune),
                  title: Text('Cosine Recognition Threshold'),
                  subtitle: Text('0.65 (Configured for high precision & anti-spoofing)'),
                ),
                const Divider(),
                const Text('Institutional Setup', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.school),
                  title: const Text('Campuses Managed'),
                  subtitle: Text(campuses.map((c) => c['campus_code']).join(', ')),
                ),
                ListTile(
                  leading: const Icon(Icons.apartment),
                  title: const Text('Common Shared Hostels'),
                  subtitle: Text(hostels.map((h) => h['hostel_name']).join(', ')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Captures [targetCount] quality-approved ArcFace 128-d embeddings in a single
/// enrollment session (Phase 4 multi-template enrollment).
Future<List<List<double>>> _captureArcFaceTemplateBatch({
  required CameraController cameraController,
  required face_tflite.FaceDetector detector,
  required FaceEmbeddingService embeddingService,
  required void Function(String status) onStatus,
  int targetCount = 5,
}) async {
  await embeddingService.loadArcFaceModel();
  final collected = <List<double>>[];
  final maxAttempts = targetCount + 4;

  for (int attempt = 1; attempt <= maxAttempts && collected.length < targetCount; attempt++) {
    onStatus('Capturing ArcFace template ${collected.length + 1}/$targetCount...');
    final photo = await cameraController.takePicture();
    final bytes = await photo.readAsBytes();
    final faces = await detector.detectFacesFromBytes(
      bytes,
      mode: face_tflite.FaceDetectionMode.standard,
    );
    if (faces.length != 1) {
      continue;
    }
    final face = faces.first;
    if (face.landmarks.leftEye == null || face.landmarks.rightEye == null) {
      continue;
    }
    final emb = await embeddingService.getArcFaceEmbedding(
      photo.path,
      face: face,
      detector: detector,
    );
    if (emb != null && emb.length == FaceEmbeddingService.arcFaceEmbeddingSize) {
      collected.add(emb);
    }
    if (collected.length < targetCount) {
      await Future.delayed(const Duration(milliseconds: 220));
    }
  }

  if (collected.length < targetCount) {
    throw Exception(
      'Captured only ${collected.length}/$targetCount clear single-face frames. '
      'Keep one face centered and well-lit, then retry.',
    );
  }
  return collected;
}
