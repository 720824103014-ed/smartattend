import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:face_detection_tflite/face_detection_tflite.dart'
    as face_tflite;
import 'package:flutter/material.dart';
import 'package:flutter_litert/flutter_litert.dart' show rotationForFrame;
import 'package:hive_flutter/hive_flutter.dart';

// Keep this only if other code in this file still uses Google ML Kit.

import 'database/database_provider.dart';
import 'face_embedding_service.dart';
import 'services/api_service.dart';
import 'services/local_database_service.dart';

// ============================================================
// VERIFICATION SCREEN
// ============================================================

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  String _selectedMeal = 'Lunch';

  final List<String> _meals = ['Breakfast', 'Lunch', 'Snacks', 'Dinner'];

  final Box _studentBox = Hive.box('students');
  final Box _mealBox = Hive.box('meal_logs');

  List<Map<String, dynamic>> get _students => _studentBox.values
      .whereType<Map>()
      .map((value) => Map<String, dynamic>.from(value))
      .toList();

  String get _today {
    final now = DateTime.now();
    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  int _countForMeal(String meal) {
    final ids = <String>{};

    for (final value in _mealBox.values) {
      if (value is! Map) continue;

      final log = Map<String, dynamic>.from(value);
      if (log['date'] != _today || log['meal'] != meal) {
        continue;
      }

      final id = (log['studentId'] ?? log['studentUuid'] ?? '').toString();

      if (id.isNotEmpty) ids.add(id);
    }

    return ids.length;
  }

  bool _alreadyTaken(Map<String, dynamic> student) {
    final id = student['id']?.toString() ?? '';
    return id.isNotEmpty &&
        _mealBox.containsKey('${id}_${_today}_$_selectedMeal');
  }

  Future<void> _logMealManually(Map<String, dynamic> student) async {
    final id = student['id']?.toString() ?? '';

    if (id.isEmpty) {
      _showMessage('Student ID is missing.', Colors.red);
      return;
    }

    final key = '${id}_${_today}_$_selectedMeal';
    final local = LocalDatabaseService(appDatabase);

    try {
      final exists = await local.hasMeal(
        studentUuid: id,
        date: _today,
        meal: _selectedMeal,
      );

      if (!mounted) return;

      if (exists || _mealBox.containsKey(key)) {
        _showMessage(
          '${student['name']} already took $_selectedMeal today.',
          Colors.orange,
        );
        return;
      }

      await ApiService.recordAttendance(
        studentUuid: id,
        meal: _selectedMeal,
        date: _today,
        verificationMethod: 'Manual',
      );

      final now = DateTime.now();

      await local.saveMeal(
        studentUuid: id,
        name: student['name']?.toString() ?? 'Unknown Student',
        rollNumber: student['rollNo']?.toString() ?? '',
        college: student['college']?.toString(),
        department: student['department']?.toString(),
        year: int.tryParse(student['year']?.toString() ?? ''),
        meal: _selectedMeal,
        date: _today,
        timestamp: now,
        verificationMethod: 'Manual',
      );

      await _mealBox.put(key, {
        'studentId': id,
        'name': student['name'],
        'rollNo': student['rollNo'],
        'college': student['college'],
        'department': student['department'],
        'year': student['year'],
        'meal': _selectedMeal,
        'date': _today,
        'timestamp': now.toIso8601String(),
        'verificationMethod': 'Manual',
      });

      if (!mounted) return;
      setState(() {});

      _showMessage(
        '${student['name']} – $_selectedMeal recorded successfully.',
        Colors.green,
      );
    } catch (e) {
      if (!mounted) return;

      final message = e.toString();
      if (message.contains('409') ||
          message.toLowerCase().contains('already')) {
        _showMessage(
          '${student['name']} already has $_selectedMeal attendance today.',
          Colors.orange,
        );
      } else {
        _showMessage('Could not record attendance: $message', Colors.red);
      }
    }
  }

  Future<void> _openFaceVerification() async {
    final meal = _selectedMeal;

    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => FaceVerificationCameraScreen(meal: meal),
      ),
    );

    if (!mounted || result == null) return;

    if (result['success'] == true) {
      setState(() {});
      final name = result['name']?.toString() ?? 'Student';
      final score = result['matchScore'];

      final suffix = score is num
          ? ' (${(score * 100).toStringAsFixed(1)}%)'
          : '';

      _showMessage('$name – $meal recorded$suffix', Colors.green);
    } else if (result['message'] != null) {
      _showMessage(result['message'].toString(), Colors.red);
    }
  }

  void _showMessage(String message, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final students = _students;
    final total = students.length;
    final present = _countForMeal(_selectedMeal);
    final absent = (total - present).clamp(0, total);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mess Counter – Verification'),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.teal.shade50,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedMeal,
                  decoration: const InputDecoration(
                    labelText: 'Current Meal',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: _meals
                      .map(
                        (meal) =>
                            DropdownMenuItem(value: meal, child: Text(meal)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedMeal = value);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _statCard('Total', '$total', Colors.blue)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statCard('Present', '$present', Colors.green),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: _statCard('Absent', '$absent', Colors.red)),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                onPressed: students.isEmpty ? null : _openFaceVerification,
                icon: const Icon(Icons.face_retouching_natural, size: 28),
                label: const Text(
                  'VERIFY FACE & MARK PRESENT',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade800,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ),
          Expanded(
            child: students.isEmpty
                ? const Center(child: Text('No students enrolled yet.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      final taken = _alreadyTaken(student);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: taken ? Colors.green : Colors.teal,
                            child: Icon(
                              taken ? Icons.check : Icons.person,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            student['name']?.toString() ?? 'Unknown Student',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${student['rollNo'] ?? ''}\n'
                            '${student['department'] ?? ''} '
                            '${student['year'] ?? ''} Year',
                          ),
                          isThreeLine: true,
                          trailing: taken
                              ? const Chip(
                                  label: Text('PRESENT'),
                                  avatar: Icon(Icons.check, size: 18),
                                )
                              : ElevatedButton(
                                  onPressed: () => _logMealManually(student),
                                  child: const Text('Mark Present'),
                                ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// FACE VERIFICATION CAMERA SCREEN
// ============================================================

class FaceVerificationCameraScreen extends StatefulWidget {
  final String meal;

  const FaceVerificationCameraScreen({super.key, required this.meal});

  @override
  State<FaceVerificationCameraScreen> createState() =>
      _FaceVerificationCameraScreenState();
}

class _FaceVerificationCameraScreenState
    extends State<FaceVerificationCameraScreen> {
  CameraController? _controller;
  face_tflite.FaceDetector? _faceDetector;

  bool _cameraReady = false;
  bool _isProcessing = false;
  bool _isDetecting = false;

  int _faceCount = 0;
  List<face_tflite.Face> _faces = [];

  String _status = 'Starting camera...';
  String? _error;

  @override
  void initState() {
    super.initState();

    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    CameraController? controller;

    try {
      debugPrint('Initializing verification camera...');

      _faceDetector = await face_tflite.FaceDetector.create(
        model: face_tflite.FaceDetectionModel.frontCamera,
        minFaceSize: 0.10,
      );

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw Exception('No cameras found.');
      }

      final selected = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      controller = CameraController(
        selected,
        ResolutionPreset.medium,
        enableAudio: false,
        // face_detection_tflite handles YUV420 on Android; desktop ignores it.
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      _controller = controller;

      setState(() {
        _cameraReady = true;
        _error = null;
        _status = 'Look at the camera';
      });

      debugPrint(
        'Camera initialized: ${selected.name}; '
        'stream support: ${controller.supportsImageStreaming()}',
      );

      if (controller.supportsImageStreaming()) {
        await controller.startImageStream(_processCameraImage);
      }
    } catch (e, stackTrace) {
      debugPrint('CAMERA INITIALIZATION ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _cameraReady = false;
        _error = e.toString();
        _status = 'Camera error';
      });
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_faceDetector == null ||
        _isDetecting ||
        !_cameraReady ||
        _isProcessing) {
      return;
    }

    _isDetecting = true;

    try {
      debugPrint(
        'Camera frame: ${image.width}x${image.height}, '
        'format=${image.format.group}, '
        'planes=${image.planes.length}',
      );

      final detector = _faceDetector;
      if (detector == null) return;

      final List<face_tflite.Face> faces;
      final cameraController = _controller;
      if (cameraController != null && (Platform.isAndroid || Platform.isIOS)) {
        final rotation = rotationForFrame(
          width: image.width,
          height: image.height,
          sensorOrientation: cameraController.description.sensorOrientation,
          isFrontCamera:
              cameraController.description.lensDirection ==
              CameraLensDirection.front,
          deviceOrientation: cameraController.value.deviceOrientation,
        );
        faces = await detector.detectFacesFromCameraImage(
          image,
          rotation: rotation,
          mode: face_tflite.FaceDetectionMode.fast,
          maxDim: 640,
        );
      } else {
        // Desktop camera frames are already upright; do not rotate them.
        faces = await detector.detectFacesFromCameraImage(
          image,
          mode: face_tflite.FaceDetectionMode.fast,
          maxDim: 640,
        );
      }

      if (!mounted) return;

      setState(() {
        _faces = faces;
        _faceCount = faces.length;
        _status = faces.isEmpty
            ? 'No face detected'
            : faces.length == 1
            ? 'One face detected – Ready'
            : 'Multiple faces detected';
      });
    } catch (e, stackTrace) {
      debugPrint('FACE DETECTION ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isDetecting = false;
    }
  }

  Future<void> _verifyFace() async {
    if (_isProcessing) return;

    if (_faceCount != 1) {
      _showMessage(
        _faceCount == 0
            ? 'No face detected. Look at the camera.'
            : 'Multiple faces detected. Only one person can verify.',
        Colors.red,
      );
      return;
    }

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      _showMessage('Camera is not ready.', Colors.red);
      return;
    }

    setState(() {
      _isProcessing = true;
      _status = 'Capturing face...';
    });

    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }

      final image = await controller.takePicture();
      if (!mounted) return;

      setState(() => _status = 'Recognizing student...');

      final matched = await FaceEmbeddingService().findBestMatch(image.path);

      if (!mounted) return;

      if (matched == null) {
        _showMessage('Face not recognized.', Colors.red);
        return;
      }

      final id = matched['id']?.toString() ?? '';
      if (id.isEmpty) {
        _showMessage('Matched student has no ID.', Colors.red);
        return;
      }

      final name = matched['name']?.toString() ?? 'Unknown Student';
      final rollNo = matched['rollNo']?.toString() ?? '';
      final college = matched['college']?.toString() ?? '';
      final department = matched['department']?.toString() ?? '';
      final year = matched['year']?.toString() ?? '';
      final score = matched['matchScore'];

      final now = DateTime.now();
      final date =
          '${now.year}-'
          '${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';

      final key = '${id}_${date}_${widget.meal}';
      final local = LocalDatabaseService(appDatabase);
      final logs = Hive.box('meal_logs');

      final alreadyTaken = await local.hasMeal(
        studentUuid: id,
        date: date,
        meal: widget.meal,
      );

      if (!mounted) return;

      if (alreadyTaken || logs.containsKey(key)) {
        _showMessage('$name already took ${widget.meal} today.', Colors.orange);
        return;
      }

      setState(() => _status = 'Saving attendance to server...');

      await ApiService.recordAttendance(
        studentUuid: id,
        meal: widget.meal,
        date: date,
        verificationMethod: 'Face Recognition',
        matchScore: score is num ? score.toDouble() : null,
      );

      if (!mounted) return;

      await local.saveMeal(
        studentUuid: id,
        name: name,
        rollNumber: rollNo,
        college: college.isEmpty ? null : college,
        department: department.isEmpty ? null : department,
        year: int.tryParse(year),
        meal: widget.meal,
        date: date,
        timestamp: now,
        verificationMethod: 'Face Recognition',
        matchScore: score is num ? score.toDouble() : null,
        imagePath: image.path,
      );

      await logs.put(key, {
        'studentId': id,
        'name': name,
        'rollNo': rollNo,
        'college': college,
        'department': department,
        'year': year,
        'meal': widget.meal,
        'date': date,
        'timestamp': now.toIso8601String(),
        'verificationMethod': 'Face Recognition',
        'matchScore': score,
        'imagePath': image.path,
      });

      if (!mounted) return;

      Navigator.pop<Map<String, dynamic>>(context, {
        'success': true,
        'studentId': id,
        'name': name,
        'rollNo': rollNo,
        'meal': widget.meal,
        'matchScore': score,
      });
    } catch (e, stackTrace) {
      debugPrint('VERIFICATION ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      final message = e.toString();

      if (message.contains('409') ||
          message.toLowerCase().contains('already')) {
        _showMessage(
          'Attendance for ${widget.meal} was already recorded.',
          Colors.orange,
        );
      } else if (message.contains('401')) {
        _showMessage(
          'Your session may have expired. Log in again.',
          Colors.red,
        );
      } else if (message.contains('403')) {
        _showMessage(
          'You do not have permission to record attendance.',
          Colors.red,
        );
      } else {
        _showMessage('Verification failed: $message', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);

        final current = _controller;
        if (current != null &&
            current.value.isInitialized &&
            !current.value.isStreamingImages) {
          try {
            await current.startImageStream(_processCameraImage);
          } catch (e) {
            debugPrint('Could not restart camera stream: $e');
          }
        }
      }
    }
  }

  void _showMessage(String message, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  void dispose() {
    final detector = _faceDetector;
    if (detector != null) unawaited(detector.dispose());
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Face Verification – ${widget.meal}'),
        backgroundColor: Colors.teal.shade900,
        foregroundColor: Colors.white,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Camera Error',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_cameraReady || _controller == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    final previewSize = _controller!.value.previewSize;

    if (previewSize == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(_controller!),
        IgnorePointer(
          child: CustomPaint(
            painter: FaceBoundingBoxPainter(
              faces: _faces,
              imageSize: Size(previewSize.height, previewSize.width),
              mirror: true,
            ),
          ),
        ),
        Positioned(top: 20, left: 20, right: 20, child: _statusBadge()),
        Positioned(
          top: 82,
          left: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Faces: $_faceCount',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 30,
          child: SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton.icon(
              onPressed: _faceCount == 1 && !_isProcessing ? _verifyFace : null,
              icon: _isProcessing
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.face, size: 28),
              label: Text(
                _isProcessing
                    ? 'VERIFYING...'
                    : _faceCount == 1
                    ? 'VERIFY FACE'
                    : 'SHOW ONE FACE',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade800,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusBadge() {
    final color = _isProcessing
        ? Colors.blue
        : _faceCount == 0
        ? Colors.orange
        : _faceCount == 1
        ? Colors.green
        : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.70),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        children: [
          Icon(
            _isProcessing
                ? Icons.cloud_upload
                : _faceCount == 1
                ? Icons.check_circle
                : _faceCount > 1
                ? Icons.warning
                : Icons.face,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _status,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// FACE BOUNDING BOX PAINTER
// ============================================================

class FaceBoundingBoxPainter extends CustomPainter {
  final List<face_tflite.Face> faces;
  final Size imageSize;
  final bool mirror;

  FaceBoundingBoxPainter({
    required this.faces,
    required this.imageSize,
    this.mirror = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (imageSize.width <= 0 || imageSize.height <= 0) {
      return;
    }

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.greenAccent;

    for (final face in faces) {
      final box = face.boundingBox;

      var left = box.topLeft.x * size.width / imageSize.width;
      final top = box.topLeft.y * size.height / imageSize.height;
      var right = box.bottomRight.x * size.width / imageSize.width;
      final bottom = box.bottomRight.y * size.height / imageSize.height;

      if (mirror) {
        final oldLeft = left;
        left = size.width - right;
        right = size.width - oldLeft;
      }

      canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), paint);
    }
  }

  @override
  bool shouldRepaint(covariant FaceBoundingBoxPainter oldDelegate) {
    return oldDelegate.faces != faces ||
        oldDelegate.imageSize != imageSize ||
        oldDelegate.mirror != mirror;
  }
}
