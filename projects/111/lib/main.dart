import 'dart:convert';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import 'database/database_provider.dart';
import 'services/local_database_service.dart';
import 'screens/login_screen.dart';
import 'face_embedding_service.dart';
import 'services/api_service.dart';

// ============================================================
// GLOBAL CAMERA LIST
// ============================================================

List<CameraDescription> cameras = [];

// The hostel ID used when registering a student in PostgreSQL.
// Change this value if the students belong to another hostel.
const int enrollmentHostelId = 1;

// ============================================================
// MAIN
// ============================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('students');
  await Hive.openBox('meal_logs');

  final permission = await Permission.camera.request();

  if (!permission.isGranted) {
    runApp(const PermissionDeniedApp());
    return;
  }

  try {
    cameras = await availableCameras();
  } catch (e) {
    debugPrint('CAMERA INITIALIZATION ERROR: $e');
    cameras = [];
  }

  runApp(const MyApp());
}

// ============================================================
// PERMISSION DENIED SCREEN
// ============================================================

class PermissionDeniedApp extends StatelessWidget {
  const PermissionDeniedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text('Hostel Food Face System')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.no_photography, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                const Text(
                  'Camera permission is required for face enrollment.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    await openAppSettings();
                  },
                  child: const Text('Open App Settings'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MAIN APP
// ============================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hostel Food Face System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      routes: {'/enrollment': (context) => const EnrollmentScreen()},
    );
  }
}

// ============================================================
// HOME SCREEN
// ============================================================

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hostel Food Face System'),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.shade50, Colors.white, Colors.teal.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.restaurant_menu,
                    size: 85,
                    color: Colors.indigo.shade800,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'HOSTEL FOOD',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'FACE RECOGNITION SYSTEM',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.blueGrey,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Select your login type to continue',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15),
                  ),
                  const SizedBox(height: 35),

                  SizedBox(
                    width: double.infinity,
                    height: 65,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.admin_panel_settings, size: 28),
                      label: const Text(
                        'Admin Login',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo.shade800,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(role: 'admin'),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 65,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.apartment, size: 28),
                      label: const Text(
                        'Hostel Warden Login',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal.shade800,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(role: 'warden'),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Secure Login • Face Verification • Meal Management',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.blueGrey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// ENROLLMENT SCREEN
// ============================================================

class EnrollmentScreen extends StatefulWidget {
  const EnrollmentScreen({super.key});

  @override
  State<EnrollmentScreen> createState() => _EnrollmentScreenState();
}

class _EnrollmentScreenState extends State<EnrollmentScreen> {
  CameraController? _controller;
  FaceDetector? _faceDetector;

  bool _isDetecting = false;
  bool _isCameraReady = false;
  bool _isSaving = false;

  int _faceCount = 0;
  String _status = 'Initializing camera...';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _rollController = TextEditingController();

  String _college = 'College A';
  String _department = 'CSE';
  String _year = '1';

  final List<String> colleges = ['College A', 'College B'];

  final List<String> departments = [
    'CSE',
    'ECE',
    'ME',
    'Civil',
    'EEE',
    'Other',
  ];

  final List<String> years = ['1', '2', '3', '4'];

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  // ============================================================
  // CAMERA INITIALIZATION
  // ============================================================

  Future<void> _initializeCamera() async {
    if (cameras.isEmpty) {
      if (mounted) {
        setState(() {
          _status = 'No camera found on this device.';
        });
      }
      return;
    }

    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    final controller = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    _controller = controller;

    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.fast,
        enableContours: false,
        enableLandmarks: false,
        enableClassification: false,
        minFaceSize: 0.1,
      ),
    );

    try {
      await controller.initialize();

      if (!mounted) return;

      setState(() {
        _isCameraReady = true;
        _status = 'Look at the camera';
      });

      await controller.startImageStream(_processCameraImage);
    } catch (e) {
      debugPrint('CAMERA ERROR: $e');

      if (mounted) {
        setState(() {
          _status = 'Camera error. Check camera permissions.';
        });
      }
    }
  }

  // ============================================================
  // REAL-TIME FACE DETECTION
  // ============================================================

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isDetecting || _faceDetector == null) return;

    _isDetecting = true;

    try {
      final inputImage = _inputImageFromCameraImage(image);

      if (inputImage == null) return;

      final faces = await _faceDetector!.processImage(inputImage);

      if (!mounted) return;

      setState(() {
        _faceCount = faces.length;

        if (faces.isEmpty) {
          _status = 'No face detected';
        } else if (faces.length == 1) {
          _status = 'One face detected - Ready to capture';
        } else {
          _status = '${faces.length} faces detected - Only one person please';
        }
      });
    } catch (e) {
      debugPrint('FACE DETECTION ERROR: $e');
    } finally {
      _isDetecting = false;
    }
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    final controller = _controller;
    if (controller == null) return null;

    final rotation = InputImageRotationValue.fromRawValue(
      controller.description.sensorOrientation,
    );

    if (rotation == null) return null;

    if (image.planes.length == 3) {
      final bytes = _yuv420ToNv21(image);

      return InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: InputImageFormat.nv21,
          bytesPerRow: image.width,
        ),
      );
    }

    if (image.planes.length == 1) {
      final plane = image.planes.first;

      return InputImage.fromBytes(
        bytes: plane.bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: InputImageFormat.nv21,
          bytesPerRow: plane.bytesPerRow,
        ),
      );
    }

    return null;
  }

  Uint8List _yuv420ToNv21(CameraImage image) {
    final width = image.width;
    final height = image.height;

    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    final nv21 = Uint8List(width * height + (width * height ~/ 2));
    var offset = 0;

    for (var row = 0; row < height; row++) {
      final rowStart = row * yPlane.bytesPerRow;

      for (var col = 0; col < width; col++) {
        final index = rowStart + col;

        if (index < yPlane.bytes.length && offset < nv21.length) {
          nv21[offset++] = yPlane.bytes[index];
        }
      }
    }

    final uvHeight = height ~/ 2;
    final uvWidth = width ~/ 2;
    final uPixelStride = uPlane.bytesPerPixel ?? 1;
    final vPixelStride = vPlane.bytesPerPixel ?? 1;

    for (var row = 0; row < uvHeight; row++) {
      for (var col = 0; col < uvWidth; col++) {
        final uIndex = row * uPlane.bytesPerRow + col * uPixelStride;
        final vIndex = row * vPlane.bytesPerRow + col * vPixelStride;

        // NV21 stores V before U.
        if (vIndex < vPlane.bytes.length && offset < nv21.length) {
          nv21[offset++] = vPlane.bytes[vIndex];
        }

        if (uIndex < uPlane.bytes.length && offset < nv21.length) {
          nv21[offset++] = uPlane.bytes[uIndex];
        }
      }
    }

    return nv21;
  }

  // ============================================================
  // CAPTURE, REGISTER WITH API, AND SAVE LOCALLY
  // ============================================================

  Future<void> _captureAndSave() async {
    if (_isSaving) return;

    if (_faceCount != 1) {
      _showMessage('Please make sure exactly one face is detected.');
      return;
    }

    final name = _nameController.text.trim();
    final rollNumber = _rollController.text.trim();

    if (name.isEmpty) {
      _showMessage("Please enter the student's name.");
      return;
    }

    if (rollNumber.isEmpty) {
      _showMessage('Please enter the roll number.');
      return;
    }

    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      _showMessage('Camera is not ready. Please try again.');
      return;
    }

    setState(() {
      _isSaving = true;
      _status = 'Capturing face...';
    });

    FaceEmbeddingService? embeddingService;
    var streamStopped = false;

    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
        streamStopped = true;
      }

      final XFile file = await controller.takePicture();

      if (mounted) {
        setState(() {
          _status = 'Generating face embedding...';
        });
      }

      embeddingService = FaceEmbeddingService();
      await embeddingService.loadModel();

      final embedding = await embeddingService.getEmbedding(file.path);

      if (embedding == null || embedding.isEmpty) {
        throw Exception('Could not generate face embedding.');
      }

      final id = const Uuid().v4();
      final yearNumber = int.tryParse(_year);

      final student = <String, dynamic>{
        'id': id,
        'name': name,
        'rollNo': rollNumber,
        'college': _college,
        'department': _department,
        'year': _year,
        'imagePath': file.path,
        'embedding': embedding,
        'enrolledAt': DateTime.now().toIso8601String(),
      };

      // STEP 1: Register the student in the backend.
      // This API call requires the currently logged-in admin token.
      if (mounted) {
        setState(() {
          _status = 'Registering student in PostgreSQL...';
        });
      }

      await ApiService.createStudent(
        studentUuid: id,
        name: name,
        rollNumber: rollNumber,
        hostelId: enrollmentHostelId,
        college: _college,
        department: _department,
        year: yearNumber,
      );

      // STEP 2: Save the student to local SQLite.
      // If this fails after server registration, the server record remains.
      await LocalDatabaseService(appDatabase).saveStudent(
        studentUuid: id,
        name: name,
        rollNumber: rollNumber,
        college: _college,
        department: _department,
        year: yearNumber,
        imagePath: file.path,
        embedding: jsonEncode(embedding),
      );

      // STEP 3: Save to Hive for existing local face verification.
      final box = Hive.box('students');
      await box.put(id, student);

      debugPrint('Student registered with backend and saved locally.');

      if (!mounted) return;

      _nameController.clear();
      _rollController.clear();

      setState(() {
        _faceCount = 0;
        _status = 'Student enrolled successfully';
      });

      _showMessage(
        'Student $name ($rollNumber) registered successfully.',
        backgroundColor: Colors.green,
      );
    } catch (e) {
      debugPrint('ENROLLMENT ERROR: $e');

      if (mounted) {
        setState(() {
          _status = 'Enrollment failed';
        });

        _showMessage(
          'Enrollment failed: ${_friendlyError(e)}',
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 6),
        );
      }
    } finally {
      embeddingService?.close();

      if (mounted) {
        try {
          if (streamStopped &&
              _controller != null &&
              _controller!.value.isInitialized &&
              !_controller!.value.isStreamingImages) {
            await _controller!.startImageStream(_processCameraImage);
          }
        } catch (e) {
          debugPrint('STREAM RESTART ERROR: $e');
        }

        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
      }
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString();

    if (message.contains('409')) {
      return 'This roll number or student is already registered.';
    }

    if (message.contains('401')) {
      return 'Your login session may have expired. Log in again.';
    }

    if (message.contains('403')) {
      return 'Only an authorized admin can enroll students.';
    }

    if (message.contains('SocketException') ||
        message.contains('Connection refused') ||
        message.contains('Failed host lookup') ||
        message.contains('TimeoutException')) {
      return 'Cannot connect to the backend. Check that the server is running and the phone can reach the configured API address.';
    }

    return message;
  }

  void _showMessage(
    String message, {
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 4),
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
          duration: duration,
        ),
      );
  }

  // ============================================================
  // SHOW SAVED STUDENTS
  // ============================================================

  void _showSavedStudents() {
    final box = Hive.box('students');
    final students = box.values.toList();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Saved Students (${students.length})'),
          content: SizedBox(
            width: double.maxFinite,
            height: 350,
            child: students.isEmpty
                ? const Center(child: Text('No students enrolled yet.'))
                : ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = Map<String, dynamic>.from(
                        students[index] as Map,
                      );

                      return ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(student['name']?.toString() ?? ''),
                        subtitle: Text(
                          '${student['rollNo'] ?? ''} | '
                          '${student['department'] ?? ''} | '
                          'Year ${student['year'] ?? ''}',
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _controller?.dispose();
    _faceDetector?.close();
    _nameController.dispose();
    _rollController.dispose();
    super.dispose();
  }

  // ============================================================
  // ENROLLMENT UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Face Enrollment'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            tooltip: 'View Saved Students',
            onPressed: _showSavedStudents,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: _isCameraReady && _controller != null
                ? CameraPreview(_controller!)
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(_status, textAlign: TextAlign.center),
                    ),
                  ),
          ),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            color: _faceCount == 1
                ? Colors.green.shade700
                : Colors.blue.shade900,
            child: Column(
              children: [
                Text(
                  _status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Faces detected: $_faceCount',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    enabled: !_isSaving,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),

                  TextField(
                    controller: _rollController,
                    enabled: !_isSaving,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Roll Number',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _college,
                          decoration: const InputDecoration(
                            labelText: 'College',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: colleges.map((college) {
                            return DropdownMenuItem<String>(
                              value: college,
                              child: Text(college),
                            );
                          }).toList(),
                          onChanged: _isSaving
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() {
                                      _college = value;
                                    });
                                  }
                                },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _department,
                          decoration: const InputDecoration(
                            labelText: 'Department',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: departments.map((department) {
                            return DropdownMenuItem<String>(
                              value: department,
                              child: Text(department),
                            );
                          }).toList(),
                          onChanged: _isSaving
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() {
                                      _department = value;
                                    });
                                  }
                                },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  DropdownButtonFormField<String>(
                    initialValue: _year,
                    decoration: const InputDecoration(
                      labelText: 'Year',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: years.map((year) {
                      return DropdownMenuItem<String>(
                        value: year,
                        child: Text('$year Year'),
                      );
                    }).toList(),
                    onChanged: _isSaving
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() {
                                _year = value;
                              });
                            }
                          },
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving || !_isCameraReady
                          ? null
                          : _captureAndSave,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.camera_alt),
                      label: Text(
                        _isSaving
                            ? 'Registering Student...'
                            : 'Capture Face & Enroll',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade800,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Student details are registered with the backend and then saved locally for face verification.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Colors.blueGrey),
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
