import 'database/database_provider.dart';
import 'services/local_database_service.dart';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'face_embedding_service.dart';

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

  List<Map<String, dynamic>> get _students {
    return _studentBox.values
        .whereType<Map>()
        .map((value) => Map<String, dynamic>.from(value))
        .toList();
  }

  String get _today {
    final now = DateTime.now();
    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  int _countForMeal(String meal) {
    return _mealBox.values.where((value) {
      if (value is! Map) return false;
      final log = Map<String, dynamic>.from(value);
      return log['date'] == _today && log['meal'] == meal;
    }).length;
  }

  bool _alreadyTaken(Map<String, dynamic> student) {
    final key = '${student['id']}_${_today}_$_selectedMeal';
    return _mealBox.containsKey(key);
  }

  Future<void> _logMealManually(Map<String, dynamic> student) async {
    final studentId = student['id']?.toString();

    if (studentId == null || studentId.isEmpty) {
      _showMessage('Student ID is missing', Colors.red);
      return;
    }

    final service = LocalDatabaseService(appDatabase);

    try {
      final alreadyTaken = await service.hasMeal(
        studentUuid: studentId,
        date: _today,
        meal: _selectedMeal,
      );

      final key = '${studentId}_${_today}_$_selectedMeal';

      if (alreadyTaken || _mealBox.containsKey(key)) {
        if (!mounted) return;
        _showMessage(
          '${student['name']} already took $_selectedMeal today',
          Colors.orange,
        );
        return;
      }

      final now = DateTime.now();

      await service.saveMeal(
        studentUuid: studentId,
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
        'studentId': studentId,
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
      _showMessage('${student['name']} – $_selectedMeal logged', Colors.green);
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not save meal: $e', Colors.red);
    }
  }

  Future<void> _openFaceVerification() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FaceVerificationCameraScreen(meal: _selectedMeal),
      ),
    );

    if (!mounted) return;

    if (result is Map) {
      final resultMap = Map<String, dynamic>.from(result);
      final success = resultMap['success'] == true;

      if (success) {
        setState(() {});
        final name = resultMap['name'] ?? 'Student';
        final score = resultMap['matchScore'];

        String scoreText = '';
        if (score is num) {
          scoreText = ' (${(score * 100).toStringAsFixed(1)}%)';
        }

        _showMessage('✓ $name – $_selectedMeal logged$scoreText', Colors.green);
      } else {
        final message = resultMap['message'] ?? 'Verification failed';
        _showMessage(message.toString(), Colors.red);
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
  Widget build(BuildContext context) {
    final students = _students;
    final totalStudents = students.length;
    final presentToday = _countForMeal(_selectedMeal);
    final absentToday = totalStudents - presentToday;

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
                  items: _meals.map((meal) {
                    return DropdownMenuItem<String>(
                      value: meal,
                      child: Text(meal),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _selectedMeal = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        'Total',
                        totalStudents.toString(),
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statCard(
                        'Present',
                        presentToday.toString(),
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statCard(
                        'Absent',
                        absentToday.toString(),
                        Colors.red,
                      ),
                    ),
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
                  disabledBackgroundColor: Colors.grey.shade400,
                ),
              ),
            ),
          ),
          Expanded(
            child: students.isEmpty
                ? const Center(
                    child: Text(
                      'No students enrolled yet.',
                      style: TextStyle(fontSize: 17, color: Colors.grey),
                    ),
                  )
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
  late FaceDetector _faceDetector;
  bool _cameraReady = false;
  bool _isProcessing = false;
  bool _isDetecting = false;
  int _faceCount = 0;
  List<Face> _faces = [];
  String _status = 'Starting camera...';
  String? _error;

  @override
  void initState() {
    super.initState();

    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.fast,
        enableContours: false,
        enableLandmarks: false,
        enableClassification: false,
        minFaceSize: 0.15,
      ),
    );

    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();

      if (cameras.isEmpty) {
        throw Exception('No camera found on this device.');
      }

      CameraDescription selectedCamera = cameras.first;

      for (final camera in cameras) {
        if (camera.lensDirection == CameraLensDirection.front) {
          selectedCamera = camera;
          break;
        }
      }

      final controller = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      _controller = controller;

      setState(() {
        _cameraReady = true;
        _status = 'Look at the camera';
      });

      await controller.startImageStream(_processCameraImage);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _status = 'Camera error';
      });
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isDetecting || !_cameraReady || _isProcessing) return;

    _isDetecting = true;

    try {
      final inputImage = _convertCameraImage(image);
      if (inputImage == null) return;

      final faces = await _faceDetector.processImage(inputImage);
      if (!mounted) return;

      setState(() {
        _faces = faces;
        _faceCount = faces.length;

        if (faces.isEmpty) {
          _status = 'No face detected';
        } else if (faces.length == 1) {
          _status = '✓ One face detected – Ready';
        } else {
          _status = '⚠ Multiple faces detected';
        }
      });
    } catch (e) {
      debugPrint('Face detection error: $e');
    } finally {
      _isDetecting = false;
    }
  }

  InputImage? _convertCameraImage(CameraImage image) {
    try {
      final controller = _controller;
      if (controller == null) return null;

      final cameraDescription = controller.description;
      final sensorOrientation = cameraDescription.sensorOrientation;

      InputImageRotation rotation;
      if (sensorOrientation == 90) {
        rotation = InputImageRotation.rotation90deg;
      } else if (sensorOrientation == 180) {
        rotation = InputImageRotation.rotation180deg;
      } else if (sensorOrientation == 270) {
        rotation = InputImageRotation.rotation270deg;
      } else {
        rotation = InputImageRotation.rotation0deg;
      }

      final format = InputImageFormatValue.fromRawValue(image.format.raw);
      if (format == null) return null;

      if (image.planes.length != 1) {
        debugPrint('Expected one NV21 plane but got ${image.planes.length}');
        return null;
      }

      final plane = image.planes.first;
      final metadata = InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      );

      return InputImage.fromBytes(bytes: plane.bytes, metadata: metadata);
    } catch (e) {
      debugPrint('Camera image conversion error: $e');
      return null;
    }
  }

  Future<void> _verifyFace() async {
    if (_isProcessing) return;

    if (_faceCount == 0) {
      _showMessage('No face detected. Look at the camera.', Colors.red);
      return;
    }

    if (_faceCount > 1) {
      _showMessage(
        'Multiple faces detected. Only one person can verify.',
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

      final XFile image = await controller.takePicture();
      if (!mounted) return;

      setState(() {
        _status = 'Recognizing student...';
      });

      final faceService = FaceEmbeddingService();
      final Map<String, dynamic>? matchedStudent = await faceService
          .findBestMatch(image.path);

      if (!mounted) return;

      if (matchedStudent == null) {
        _showMessage('Face not recognized.', Colors.red);
        return;
      }

      final studentId = matchedStudent['id'];
      final studentName =
          matchedStudent['name']?.toString() ?? 'Unknown Student';
      final rollNo = matchedStudent['rollNo']?.toString() ?? '';
      final college = matchedStudent['college']?.toString() ?? '';
      final department = matchedStudent['department']?.toString() ?? '';
      final year = matchedStudent['year']?.toString() ?? '';
      final matchScore = matchedStudent['matchScore'];

      if (studentId == null || studentId.toString().isEmpty) {
        _showMessage('Matched student has no ID.', Colors.red);
        return;
      }

      // Define the date and key only once.
      final now = DateTime.now();
      final dateStr =
          '${now.year}-'
          '${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';
      final mealKey = '${studentId}_${dateStr}_${widget.meal}';

      final service = LocalDatabaseService(appDatabase);

      // Check SQLite and Hive before saving.
      final alreadyTaken = await service.hasMeal(
        studentUuid: studentId.toString(),
        date: dateStr,
        meal: widget.meal,
      );

      if (!mounted) return;

      if (alreadyTaken || Hive.box('meal_logs').containsKey(mealKey)) {
        _showMessage(
          '$studentName already took ${widget.meal} today.',
          Colors.orange,
        );
        return;
      }

      // Save to SQLite.
      await service.saveMeal(
        studentUuid: studentId.toString(),
        name: studentName,
        rollNumber: rollNo,
        college: college.isEmpty ? null : college,
        department: department.isEmpty ? null : department,
        year: int.tryParse(year),
        meal: widget.meal,
        date: dateStr,
        timestamp: now,
        verificationMethod: 'Face Recognition',
        matchScore: matchScore is num ? matchScore.toDouble() : null,
        imagePath: image.path,
      );

      // Retain Hive compatibility for the current dashboard.
      await Hive.box('meal_logs').put(mealKey, {
        'studentId': studentId,
        'name': studentName,
        'rollNo': rollNo,
        'college': college,
        'department': department,
        'year': year,
        'meal': widget.meal,
        'date': dateStr,
        'timestamp': now.toIso8601String(),
        'verificationMethod': 'Face Recognition',
        'matchScore': matchScore,
        'imagePath': image.path,
      });

      if (!mounted) return;

      Navigator.pop(context, {
        'success': true,
        'studentId': studentId,
        'name': studentName,
        'rollNo': rollNo,
        'meal': widget.meal,
        'matchScore': matchScore,
      });
    } catch (e) {
      debugPrint('Face verification error: $e');
      if (!mounted) return;
      _showMessage('Verification failed: $e', Colors.red);
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;

          if (_faceCount == 1) {
            _status = '✓ One face detected – Ready';
          } else if (_faceCount > 1) {
            _status = '⚠ Multiple faces detected';
          } else {
            _status = 'No face detected';
          }
        });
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
    _faceDetector.close();

    final controller = _controller;
    if (controller != null) {
      controller.dispose();
    }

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

    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(_controller!),
        IgnorePointer(
          child: CustomPaint(
            painter: FaceBoundingBoxPainter(
              faces: _faces,
              imageSize: Size(
                _controller!.value.previewSize!.height,
                _controller!.value.previewSize!.width,
              ),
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
          child: Column(
            children: [
              if (_faceCount > 1)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.90),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning, color: Colors.white),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Multiple faces detected.\n'
                          'Only one person is allowed.',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: (_faceCount == 1 && !_isProcessing)
                      ? _verifyFace
                      : null,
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
            ],
          ),
        ),
      ],
    );
  }

  Widget _statusBadge() {
    Color color;

    if (_faceCount == 0) {
      color = Colors.orange;
    } else if (_faceCount == 1) {
      color = Colors.green;
    } else {
      color = Colors.red;
    }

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
            _faceCount == 1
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
  final List<Face> faces;
  final Size imageSize;
  final bool mirror;

  FaceBoundingBoxPainter({
    required this.faces,
    required this.imageSize,
    this.mirror = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (imageSize.width == 0 || imageSize.height == 0) return;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.greenAccent;

    for (final face in faces) {
      final rect = face.boundingBox;

      double left = rect.left * size.width / imageSize.width;
      double top = rect.top * size.height / imageSize.height;
      double right = rect.right * size.width / imageSize.width;
      double bottom = rect.bottom * size.height / imageSize.height;

      if (mirror) {
        final mirroredLeft = size.width - right;
        final mirroredRight = size.width - left;
        left = mirroredLeft;
        right = mirroredRight;
      }

      final box = Rect.fromLTRB(left, top, right, bottom);
      canvas.drawRect(box, paint);
    }
  }

  @override
  bool shouldRepaint(covariant FaceBoundingBoxPainter oldDelegate) {
    return oldDelegate.faces != faces ||
        oldDelegate.imageSize != imageSize ||
        oldDelegate.mirror != mirror;
  }
}
