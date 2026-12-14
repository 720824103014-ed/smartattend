import 'dart:io';
import 'dart:math';

import 'package:face_detection_tflite/face_detection_tflite.dart' as face_tflite;
import 'package:flutter/foundation.dart';
import 'package:flutter_litert/flutter_litert.dart' as litert;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image/image.dart' as img;

enum MatchDecision { verified, ambiguous, unknown }

class FaceMatchResult {
  final MatchDecision decision;
  final Map<String, dynamic>? matchedStudent;
  final double bestScore;
  final double secondBestScore;
  final double margin;
  final String reason;

  const FaceMatchResult({
    required this.decision,
    required this.matchedStudent,
    required this.bestScore,
    required this.secondBestScore,
    required this.margin,
    required this.reason,
  });
}

class FaceEmbeddingService {
  face_tflite.FaceDetector? _ownedDetector;
  litert.Interpreter? _arcFaceInterpreter;

  static const int inputSize = 112;
  static const int embeddingSize = 192;
  static const int arcFaceEmbeddingSize = 128;
  static const String arcFaceModelAsset =
      'assets/models/arcface_mobilefacenet.tflite';
  static const String arcFaceModelVersion = 'ArcFace-MobileFaceNet-v1';

  // ==========================================================
  // LOAD MOBILEFACENET + ALIGNED FACE DETECTOR
  // ==========================================================

  Future<void> loadModel() async {
    if (_ownedDetector != null && _ownedDetector!.isReady) {
      return;
    }

    try {
      debugPrint('Loading aligned MobileFaceNet pipeline...');
      _ownedDetector = await face_tflite.FaceDetector.create(
        model: face_tflite.FaceDetectionModel.frontCamera,
        minFaceSize: 0.10,
      );
      debugPrint('Aligned MobileFaceNet pipeline loaded successfully');
    } catch (e, stackTrace) {
      debugPrint('FAILED TO LOAD MOBILEFACENET');
      debugPrint('Error: $e');
      debugPrint('StackTrace: $stackTrace');
      _ownedDetector = null;
      rethrow;
    }
  }

  // ==========================================================
  // GENERATE ALIGNED FACE EMBEDDING (192-D)
  // ==========================================================

  Future<List<double>?> getEmbedding(
    String imagePath, {
    face_tflite.FaceDetector? detector,
  }) async {
    try {
      face_tflite.FaceDetector? activeDetector = detector;
      if (activeDetector == null || !activeDetector.isReady) {
        await loadModel();
        activeDetector = _ownedDetector;
      }

      if (activeDetector == null || !activeDetector.isReady) {
        throw Exception('FaceDetector is not initialized');
      }

      final bytes = await File(imagePath).readAsBytes();
      final faces = await activeDetector.detectFacesFromBytes(
        bytes,
        mode: face_tflite.FaceDetectionMode.standard,
      );

      if (faces.isEmpty) {
        debugPrint('No face detected in captured image for embedding.');
        return null;
      }
      if (faces.length > 1) {
        debugPrint('Multiple faces (${faces.length}) detected in captured image.');
        return null;
      }

      final Float32List rawEmbedding = await activeDetector.getFaceEmbedding(
        faces.first,
        bytes,
      );

      final embedding = rawEmbedding.map((v) => v.toDouble()).toList();
      if (embedding.length != embeddingSize) {
        throw Exception('Unexpected embedding dimension: ${embedding.length}');
      }

      final normalized = _normalizeEmbedding(embedding);
      debugPrint('Aligned 192-d face embedding generated successfully');
      return normalized;
    } catch (e, stackTrace) {
      debugPrint('========================================');
      debugPrint('MOBILEFACENET EMBEDDING ERROR');
      debugPrint('Error: $e');
      debugPrint('StackTrace: $stackTrace');
      debugPrint('========================================');
      return null;
    }
  }

  // ==========================================================
  // NORMALIZE FACE EMBEDDING
  // ==========================================================

  List<double> _normalizeEmbedding(List<double> embedding) {
    double sum = 0.0;

    for (final value in embedding) {
      sum += value * value;
    }

    final norm = sqrt(sum);

    if (norm == 0) {
      return embedding;
    }

    return embedding.map((value) => value / norm).toList();
  }

  // ==========================================================
  // COSINE SIMILARITY
  // ==========================================================

  double cosineSimilarity(List<double> a, List<double> b) {
    if (a.length != b.length) {
      return -1.0;
    }

    double dot = 0.0;
    double normA = 0.0;
    double normB = 0.0;

    for (int i = 0; i < a.length; i++) {
      dot += a[i] * b[i];

      normA += a[i] * a[i];

      normB += b[i] * b[i];
    }

    if (normA == 0 || normB == 0) {
      return 0.0;
    }

    return dot / (sqrt(normA) * sqrt(normB));
  }

  // ==========================================================
  // FIND BEST STUDENT MATCH
  // ==========================================================

  Future<Map<String, dynamic>?> findBestMatch(String liveImagePath) async {
    try {
      // ======================================================
      // LOAD MODEL
      // ======================================================

      await loadModel();

      // ======================================================
      // GENERATE LIVE EMBEDDING
      // ======================================================

      final liveEmbedding = await getEmbedding(liveImagePath);

      if (liveEmbedding == null) {
        debugPrint('Could not generate live face embedding');

        return null;
      }

      // ======================================================
      // OPEN STUDENT DATABASE
      // ======================================================

      final studentBox = Hive.box('students');

      double bestScore = -1.0;

      Map<String, dynamic>? bestStudent;

      // ======================================================
      // MATCHING THRESHOLD
      // ======================================================

      const double threshold = 0.83;

      // ======================================================
      // COMPARE WITH ALL ENROLLED STUDENTS
      // ======================================================

      for (final value in studentBox.values) {
        if (value is! Map) {
          continue;
        }

        final student = Map<String, dynamic>.from(value);

        // ----------------------------------------------------
        // Skip students without embeddings
        // ----------------------------------------------------

        if (student['embedding'] == null) {
          debugPrint(
            'Skipping ${student['name']} '
            '- no embedding',
          );

          continue;
        }

        // ----------------------------------------------------
        // Convert stored embedding safely
        // ----------------------------------------------------

        final rawEmbedding = student['embedding'];

        if (rawEmbedding is! List) {
          debugPrint(
            'Skipping ${student['name']} '
            '- invalid embedding',
          );

          continue;
        }

        final storedEmbedding = rawEmbedding
            .map((value) => (value as num).toDouble())
            .toList();

        // ----------------------------------------------------
        // Make sure dimensions match
        // ----------------------------------------------------

        if (storedEmbedding.length != liveEmbedding.length) {
          debugPrint(
            'Skipping ${student['name']} '
            '- embedding size mismatch',
          );

          continue;
        }

        // ----------------------------------------------------
        // COSINE SIMILARITY
        // ----------------------------------------------------

        final score = cosineSimilarity(liveEmbedding, storedEmbedding);

        debugPrint(
          'Student: ${student['name']} '
          '| Score: $score',
        );

        // ----------------------------------------------------
        // KEEP BEST MATCH
        // ----------------------------------------------------

        if (score > bestScore) {
          bestScore = score;

          bestStudent = student;
        }
      }

      // ======================================================
      // CHECK THRESHOLD
      // ======================================================

      if (bestStudent != null && bestScore > threshold) {
        bestStudent['matchScore'] = bestScore;

        debugPrint(
          'MATCH FOUND: '
          '${bestStudent['name']}',
        );

        debugPrint('MATCH SCORE: $bestScore');

        return bestStudent;
      }

      // ======================================================
      // NO MATCH
      // ======================================================

      debugPrint('No matching student found');

      debugPrint('Best score: $bestScore');

      return null;
    } catch (e, stackTrace) {
      debugPrint('========================================');

      debugPrint('FACE MATCHING ERROR');

      debugPrint('Error: $e');

      debugPrint('StackTrace: $stackTrace');

      debugPrint('========================================');

      return null;
    }
  }

  // ==========================================================
  // ARCFACE MOBILENET (112x112 -> 128-D) VIA LITERT
  // ==========================================================

  Future<void> loadArcFaceModel({String? modelFilePath}) async {
    if (_arcFaceInterpreter != null) return;
    final options = litert.InterpreterOptions()..threads = 4;
    if (modelFilePath != null) {
      _arcFaceInterpreter = litert.Interpreter.fromFile(
        File(modelFilePath),
        options: options,
      );
    } else {
      _arcFaceInterpreter = await litert.Interpreter.fromAsset(
        arcFaceModelAsset,
        options: options,
      );
    }
    _arcFaceInterpreter!.allocateTensors();
    debugPrint('ArcFace MobileFaceNet loaded ($arcFaceModelVersion)');
  }

  /// Extracts a normalized 128-d ArcFace embedding from an image file.
  Future<List<double>?> getArcFaceEmbedding(
    String imagePath, {
    face_tflite.Face? face,
    face_tflite.FaceDetector? detector,
    String? modelFilePath,
  }) async {
    try {
      await loadArcFaceModel(modelFilePath: modelFilePath);

      final bytes = await File(imagePath).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        debugPrint('ArcFace: unable to decode image at $imagePath');
        return null;
      }

      var targetFace = face;
      if (targetFace == null) {
        var activeDetector = detector ?? _ownedDetector;
        if (activeDetector == null) {
          await loadModel();
          activeDetector = _ownedDetector;
        }
        if (activeDetector == null) {
          debugPrint('ArcFace: face detector not available');
          return null;
        }
        final faces = await activeDetector.detectFacesFromBytes(
          bytes,
          mode: face_tflite.FaceDetectionMode.standard,
        );
        if (faces.isEmpty) {
          debugPrint('ArcFace: no face detected');
          return null;
        }
        if (faces.length > 1) {
          debugPrint('ArcFace: multiple faces detected (${faces.length})');
          return null;
        }
        targetFace = faces.first;
      }

      return getArcFaceEmbeddingFromImage(decoded, face: targetFace);
    } catch (e, stackTrace) {
      debugPrint('ArcFace getArcFaceEmbedding error: $e\n$stackTrace');
      return null;
    }
  }

  /// Extracts a normalized 128-d ArcFace embedding from a decoded [img.Image].
  List<double>? getArcFaceEmbeddingFromImage(
    img.Image decodedImage, {
    face_tflite.Face? face,
  }) {
    if (_arcFaceInterpreter == null) {
      throw StateError('ArcFace interpreter not loaded. Call loadArcFaceModel() first.');
    }

    final img.Image aligned = face != null
        ? alignFace112(decodedImage, face)
        : img.copyResize(
            decodedImage,
            width: inputSize,
            height: inputSize,
            interpolation: img.Interpolation.linear,
          );

    final tensors = buildArcFaceNchwPair(aligned);
    return getArcFaceEmbeddingFromNchw(tensors.$1, tensors.$2);
  }

  /// Aligns a face to 112x112 using InsightFace/ArcFace 2-eye similarity transform.
  /// Falls back to bounding-box crop if eye landmarks are missing.
  static img.Image alignFace112(img.Image src, face_tflite.Face face) {
    final leftEye = face.landmarks.leftEye;
    final rightEye = face.landmarks.rightEye;

    if (leftEye == null || rightEye == null) {
      final box = face.boundingBox;
      final x = box.left.round().clamp(0, src.width - 1);
      final y = box.top.round().clamp(0, src.height - 1);
      final w = box.width.round().clamp(1, src.width - x);
      final h = box.height.round().clamp(1, src.height - y);
      final cropped = img.copyCrop(src, x: x, y: y, width: w, height: h);
      return img.copyResize(
        cropped,
        width: inputSize,
        height: inputSize,
        interpolation: img.Interpolation.linear,
      );
    }

    // Standard ArcFace 112x112 reference eye coordinates.
    const double tLeftX = 38.2946;
    const double tLeftY = 51.6963;
    const double tRightX = 73.5318;
    const double tRightY = 51.5014;
    const double tMidX = (tLeftX + tRightX) * 0.5;
    const double tMidY = (tLeftY + tRightY) * 0.5;
    const double tVecX = tRightX - tLeftX;
    const double tVecY = tRightY - tLeftY;
    const double denom = tVecX * tVecX + tVecY * tVecY;

    final double sMidX = (leftEye.x + rightEye.x) * 0.5;
    final double sMidY = (leftEye.y + rightEye.y) * 0.5;
    final double sVecX = rightEye.x - leftEye.x;
    final double sVecY = rightEye.y - leftEye.y;

    final double a = (sVecX * tVecX + sVecY * tVecY) / denom;
    final double b = (sVecY * tVecX - sVecX * tVecY) / denom;

    final out = img.Image(width: inputSize, height: inputSize);
    for (int v = 0; v < inputSize; v++) {
      final double dv = v - tMidY;
      for (int u = 0; u < inputSize; u++) {
        final double du = u - tMidX;
        final double sx = sMidX + a * du - b * dv;
        final double sy = sMidY + b * du + a * dv;

        final int x0 = sx.floor();
        final int y0 = sy.floor();
        final int x1 = x0 + 1;
        final int y1 = y0 + 1;
        final double wx = sx - x0;
        final double wy = sy - y0;

        final p00 = src.getPixel(x0.clamp(0, src.width - 1), y0.clamp(0, src.height - 1));
        final p10 = src.getPixel(x1.clamp(0, src.width - 1), y0.clamp(0, src.height - 1));
        final p01 = src.getPixel(x0.clamp(0, src.width - 1), y1.clamp(0, src.height - 1));
        final p11 = src.getPixel(x1.clamp(0, src.width - 1), y1.clamp(0, src.height - 1));

        final double r = (1 - wy) * ((1 - wx) * p00.r + wx * p10.r) +
            wy * ((1 - wx) * p01.r + wx * p11.r);
        final double g = (1 - wy) * ((1 - wx) * p00.g + wx * p10.g) +
            wy * ((1 - wx) * p01.g + wx * p11.g);
        final double bl = (1 - wy) * ((1 - wx) * p00.b + wx * p10.b) +
            wy * ((1 - wx) * p01.b + wx * p11.b);

        out.setPixelRgb(
          u,
          v,
          r.round().clamp(0, 255),
          g.round().clamp(0, 255),
          bl.round().clamp(0, 255),
        );
      }
    }
    return out;
  }

  /// Builds NCHW [1, 3, 112, 112] float32 tensors in [0.0, 1.0] RGB
  /// for original and horizontally flipped TTA inputs.
  static (Float32List, Float32List) buildArcFaceNchwPair(img.Image aligned112) {
    const int planeSize = inputSize * inputSize;
    final orig = Float32List(3 * planeSize);
    final flip = Float32List(3 * planeSize);

    for (int y = 0; y < inputSize; y++) {
      final rowOffset = y * inputSize;
      for (int x = 0; x < inputSize; x++) {
        final px = aligned112.getPixel(x, y);
        final r = px.r / 255.0;
        final g = px.g / 255.0;
        final b = px.b / 255.0;

        final idx = rowOffset + x;
        orig[idx] = r;
        orig[planeSize + idx] = g;
        orig[2 * planeSize + idx] = b;

        final flipIdx = rowOffset + (inputSize - 1 - x);
        flip[flipIdx] = r;
        flip[planeSize + flipIdx] = g;
        flip[2 * planeSize + flipIdx] = b;
      }
    }
    return (orig, flip);
  }

  /// Runs LiteRT inference on [1, 3, 112, 112] NCHW pair (original + horizontal flip)
  /// and returns an L2-normalized 128-d embedding.
  List<double> getArcFaceEmbeddingFromNchw(
    Float32List nchwOriginal,
    Float32List nchwFlipped,
  ) {
    final interp = _arcFaceInterpreter;
    if (interp == null) {
      throw StateError('ArcFace interpreter not loaded.');
    }

    final in0 = nchwOriginal.reshape([1, 3, inputSize, inputSize]);
    final in1 = nchwFlipped.reshape([1, 3, inputSize, inputSize]);
    final outBuffer = List.generate(
      2,
      (_) => List<double>.filled(arcFaceEmbeddingSize, 0.0),
    );

    interp.runForMultipleInputs([in0, in1], {0: outBuffer});

    final combined = List<double>.filled(arcFaceEmbeddingSize, 0.0);
    for (int i = 0; i < arcFaceEmbeddingSize; i++) {
      combined[i] = 0.5 * (outBuffer[0][i] + outBuffer[1][i]);
    }
    return l2Normalize(combined);
  }

  static List<double> l2Normalize(List<double> raw) {
    double sumSq = 0.0;
    for (final v in raw) {
      sumSq += v * v;
    }
    final norm = sqrt(sumSq);
    if (norm <= 0.0) return List<double>.from(raw);
    return raw.map((v) => v / norm).toList(growable: false);
  }

  /// Phase 5 face-quality gate before recognition/enrollment.
  /// Returns null when quality is acceptable, or a user-facing reason otherwise.
  static String? validateFaceQuality(
    face_tflite.Face face, {
    required int imageWidth,
    required int imageHeight,
  }) {
    final leftEye = face.landmarks.leftEye;
    final rightEye = face.landmarks.rightEye;
    if (leftEye == null || rightEye == null) {
      return 'Eyes not clearly visible — look straight at the camera.';
    }
    final box = face.boundingBox;
    if (box.width < imageWidth * 0.14 || box.height < imageHeight * 0.14) {
      return 'Face too far away — move closer to the camera.';
    }
    final dx = rightEye.x - leftEye.x;
    final dy = rightEye.y - leftEye.y;
    final eyeDist = sqrt(dx * dx + dy * dy);
    if (eyeDist < 22.0) {
      return 'Face resolution too low — move closer.';
    }
    return null;
  }

  /// Phase 5 three-outcome identity matcher (Verified / Ambiguous / Unknown).
  /// Computes each distinct student's max cosine similarity across all their
  /// templates of matching dimension, then checks both threshold and margin.
  FaceMatchResult matchEmbedding3Outcome({
    required List<double> liveEmbedding,
    required Iterable<Map<String, dynamic>> candidates,
    double verifiedThreshold = 0.58,
    double ambiguousFloor = 0.45,
    double minMargin = 0.08,
  }) {
    final bestPerStudent = <String, ({Map<String, dynamic> student, double score})>{};

    for (final student in candidates) {
      if (student['is_active'] == false) continue;
      final uuid = (student['student_uuid'] ?? student['id'] ?? '').toString();
      if (uuid.isEmpty) continue;

      final candidateVecs = <List<double>>[];
      final rawArc = student['arcface_embeddings'];
      if (rawArc is List) {
        for (final item in rawArc) {
          if (item is List && item.length == liveEmbedding.length) {
            candidateVecs.add(item.map((e) => (e as num).toDouble()).toList());
          }
        }
      }
      if (candidateVecs.isEmpty) {
        final rawSingle = student['embedding'];
        if (rawSingle is List && rawSingle.length == liveEmbedding.length) {
          candidateVecs.add(rawSingle.map((e) => (e as num).toDouble()).toList());
        }
      }
      if (candidateVecs.isEmpty) continue;

      double studentMax = -1.0;
      for (final vec in candidateVecs) {
        final score = cosineSimilarity(liveEmbedding, vec);
        if (score > studentMax) studentMax = score;
      }

      final prev = bestPerStudent[uuid];
      if (prev == null || studentMax > prev.score) {
        bestPerStudent[uuid] = (student: student, score: studentMax);
      }
    }

    if (bestPerStudent.isEmpty) {
      return const FaceMatchResult(
        decision: MatchDecision.unknown,
        matchedStudent: null,
        bestScore: -1.0,
        secondBestScore: -1.0,
        margin: 0.0,
        reason: 'No registered face templates available for matching.',
      );
    }

    final ranked = bestPerStudent.values.toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    final best = ranked[0];
    final secondBestScore = ranked.length > 1 ? ranked[1].score : -1.0;
    final margin = ranked.length > 1 ? (best.score - secondBestScore) : best.score;

    if (best.score >= verifiedThreshold) {
      if (ranked.length > 1 && margin < minMargin) {
        return FaceMatchResult(
          decision: MatchDecision.ambiguous,
          matchedStudent: null,
          bestScore: best.score,
          secondBestScore: secondBestScore,
          margin: margin,
          reason:
              'Ambiguous match (margin ${(margin * 100).toStringAsFixed(1)}% < ${(minMargin * 100).toStringAsFixed(1)}%). Please hold steady and re-capture.',
        );
      }
      return FaceMatchResult(
        decision: MatchDecision.verified,
        matchedStudent: Map<String, dynamic>.from(best.student)
          ..['matchScore'] = best.score,
        bestScore: best.score,
        secondBestScore: secondBestScore,
        margin: margin,
        reason: 'Verified (${(best.score * 100).toStringAsFixed(1)}%)',
      );
    }

    if (best.score >= ambiguousFloor) {
      return FaceMatchResult(
        decision: MatchDecision.ambiguous,
        matchedStudent: null,
        bestScore: best.score,
        secondBestScore: secondBestScore,
        margin: margin,
        reason:
            'Uncertain match (${(best.score * 100).toStringAsFixed(1)}%). Please look at the camera and try again.',
      );
    }

    return FaceMatchResult(
      decision: MatchDecision.unknown,
      matchedStudent: null,
      bestScore: best.score,
      secondBestScore: secondBestScore,
      margin: margin,
      reason:
          'Unknown person (${(best.score * 100).toStringAsFixed(1)}%). Attendance rejected.',
    );
  }

  // ==========================================================
  // CLOSE MODEL
  // ==========================================================

  void close() {
    debugPrint('Closing aligned MobileFaceNet detector');
    _ownedDetector?.dispose();
    _ownedDetector = null;
    _arcFaceInterpreter?.close();
    _arcFaceInterpreter = null;
  }
}
