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

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final permission = await Permission.camera.request();

  await Hive.initFlutter();
  await Hive.openBox('students');
  await Hive.openBox('meal_logs');

  if (!permission.isGranted) {
    runApp(const PermissionDeniedApp());
    return;
  }

  cameras = await availableCameras();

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
        body: const Center(
          child: Text(
            'Camera permission is required.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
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
    );
  }
}

// ============================================================
// HOME SCREEN - ADMIN AND WARDEN LOGIN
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

                  // ADMIN LOGIN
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

                  // HOSTEL WARDEN LOGIN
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
  String _status = 'Initializing...';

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

  Future<void> _initializeCamera() async {
    if (cameras.isEmpty) {
      if (mounted) {
        setState(() {
          _status = 'No camera found';
        });
      }
      return;
    }

    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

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
      await _controller!.initialize();

      if (!mounted) return;

      setState(() {
        _isCameraReady = true;
        _status = 'Look at the camera';
      });

      await _controller!.startImageStream(_processCameraImage);
    } catch (e) {
      debugPrint('CAMERA ERROR: $e');

      if (mounted) {
        setState(() {
          _status = 'Camera error: $e';
        });
      }
    }
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isDetecting || _faceDetector == null) {
      return;
    }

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
          _status = 'Face Detected - Ready to Capture';
        } else {
          _status =
              '${faces.length} faces detected - '
              'Only one person please';
        }
      });
    } catch (e) {
      debugPrint('FACE DETECTION ERROR: $e');
    } finally {
      _isDetecting = false;
    }
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    if (_controller == null) return null;

    final camera = _controller!.description;

    final rotation = InputImageRotationValue.fromRawValue(
      camera.sensorOrientation,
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
    final int width = image.width;
    final int height = image.height;

    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    final Uint8List nv21 = Uint8List(width * height + (width * height ~/ 2));

    int offset = 0;

    // Y PLANE
    for (int row = 0; row < height; row++) {
      final int rowStart = row * yPlane.bytesPerRow;

      for (int col = 0; col < width; col++) {
        final int index = rowStart + col;

        if (index < yPlane.bytes.length && offset < nv21.length) {
          nv21[offset++] = yPlane.bytes[index];
        }
      }
    }

    // UV PLANES
    final int uvHeight = height ~/ 2;
    final int uvWidth = width ~/ 2;

    final int uRowStride = uPlane.bytesPerRow;
    final int vRowStride = vPlane.bytesPerRow;

    final int uPixelStride = uPlane.bytesPerPixel ?? 1;

    final int vPixelStride = vPlane.bytesPerPixel ?? 1;

    for (int row = 0; row < uvHeight; row++) {
      for (int col = 0; col < uvWidth; col++) {
        final int uIndex = row * uRowStride + col * uPixelStride;

        final int vIndex = row * vRowStride + col * vPixelStride;

        // NV21 uses V followed by U.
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
  // CAPTURE AND SAVE STUDENT
  // ============================================================

  Future<void> _captureAndSave() async {
    if (_faceCount != 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please make sure exactly one face is detected.'),
        ),
      );
      return;
    }

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter the student's name.")),
      );
      return;
    }

    if (_rollController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the roll number.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _status = 'Capturing face...';
    });

    try {
      if (_controller != null && _controller!.value.isStreamingImages) {
        await _controller!.stopImageStream();
      }

      final XFile file = await _controller!.takePicture();

      debugPrint('Face image captured: ${file.path}');

      if (mounted) {
        setState(() {
          _status = 'Generating face embedding...';
        });
      }

      final embeddingService = FaceEmbeddingService();

      try {
        await embeddingService.loadModel();

        final embedding = await embeddingService.getEmbedding(file.path);

        if (embedding == null || embedding.isEmpty) {
          throw Exception('Could not generate face embedding.');
        }

        debugPrint(
          'Face embedding generated: '
          '${embedding.length} values',
        );

        final box = Hive.box('students');
        final String id = const Uuid().v4();

        final Map<String, dynamic> student = {
          'id': id,
          'name': _nameController.text.trim(),
          'rollNo': _rollController.text.trim(),
          'college': _college,
          'department': _department,
          'year': _year,
          'imagePath': file.path,
          'embedding': embedding,
          'enrolledAt': DateTime.now().toIso8601String(),
        };

        // Save to SQLite.
        await LocalDatabaseService(appDatabase).saveStudent(
          studentUuid: id,
          name: student['name']?.toString() ?? '',
          rollNumber: student['rollNo']?.toString() ?? '',
          college: student['college']?.toString(),
          department: student['department']?.toString(),
          year: int.tryParse(student['year']?.toString() ?? ''),
          imagePath: student['imagePath']?.toString(),
          embedding: jsonEncode(embedding),
        );

        debugPrint('Student saved to SQLite successfully');

        // Save to Hive for existing face verification.
        await box.put(id, student);

        debugPrint('Student saved to Hive successfully');
      } finally {
        embeddingService.close();
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved: ${_nameController.text}'),
          backgroundColor: Colors.green,
        ),
      );

      _nameController.clear();
      _rollController.clear();

      setState(() {
        _faceCount = 0;
        _status = 'Student saved successfully';
      });

      await _controller!.startImageStream(_processCameraImage);
    } catch (e) {
      debugPrint('SAVE ERROR: $e');

      if (mounted) {
        setState(() {
          _status = 'Enrollment failed';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );

        try {
          if (_controller != null && !_controller!.value.isStreamingImages) {
            await _controller!.startImageStream(_processCameraImage);
          }
        } catch (streamError) {
          debugPrint('STREAM RESTART ERROR: $streamError');
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ============================================================
  // SHOW SAVED STUDENTS
  // ============================================================

  void _showSavedStudents() {
    final box = Hive.box('students');
    final students = box.values.toList();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Saved Students (${students.length})'),
          content: SizedBox(
            width: double.maxFinite,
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
                          '${student['rollNo']} | '
                          '${student['department']} | '
                          'Year ${student['year']}',
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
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
        title: const Text('Face Enrollment Demo'),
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
                : Center(child: Text(_status, textAlign: TextAlign.center)),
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
                  'Faces: $_faceCount',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),

                  const SizedBox(height: 8),

                  TextField(
                    controller: _rollController,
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
                          onChanged: (value) {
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
                          onChanged: (value) {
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
                    onChanged: (value) {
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
                      onPressed: _isSaving ? null : _captureAndSave,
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
                            ? 'Generating Face ID...'
                            : 'Capture Face & Save',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade800,
                        foregroundColor: Colors.white,
                      ),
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
