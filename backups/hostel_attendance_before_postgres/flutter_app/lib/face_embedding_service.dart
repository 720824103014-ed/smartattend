import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class FaceEmbeddingService {
  Interpreter? _interpreter;

  static const int inputSize = 112;
  static const int embeddingSize = 192;

  // ==========================================================
  // LOAD MOBILEFACENET
  // ==========================================================

  Future<void> loadModel() async {
    if (_interpreter != null) {
      return;
    }

    try {
      debugPrint('Loading MobileFaceNet...');

      _interpreter = await Interpreter.fromAsset(
        'assets/models/mobilefacenet.tflite',
      );

      debugPrint('MobileFaceNet loaded successfully');

      final inputTensor = _interpreter!.getInputTensor(0);
      final outputTensor = _interpreter!.getOutputTensor(0);

      debugPrint('INPUT shape: ${inputTensor.shape}');
      debugPrint('INPUT type: ${inputTensor.type}');
      debugPrint('OUTPUT shape: ${outputTensor.shape}');
      debugPrint('OUTPUT type: ${outputTensor.type}');
    } catch (e, stackTrace) {
      debugPrint('FAILED TO LOAD MOBILEFACENET');
      debugPrint('Error: $e');
      debugPrint('StackTrace: $stackTrace');

      _interpreter = null;

      rethrow;
    }
  }

  // ==========================================================
  // GENERATE FACE EMBEDDING
  // ==========================================================

  Future<List<double>?> getEmbedding(String imagePath) async {
    try {
      // Make sure model is loaded
      if (_interpreter == null) {
        await loadModel();
      }

      if (_interpreter == null) {
        throw Exception('MobileFaceNet interpreter is null');
      }

      debugPrint('Reading image: $imagePath');

      // ======================================================
      // READ IMAGE
      // ======================================================

      final bytes = await File(imagePath).readAsBytes();

      final original = img.decodeImage(bytes);

      if (original == null) {
        throw Exception('Could not decode captured image');
      }

      debugPrint(
        'Original image: '
        '${original.width} x ${original.height}',
      );

      // ======================================================
      // RESIZE TO 112 x 112
      // ======================================================

      final resized = img.copyResize(
        original,
        width: inputSize,
        height: inputSize,
        interpolation: img.Interpolation.linear,
      );

      debugPrint(
        'Image resized to '
        '$inputSize x $inputSize',
      );

      // ======================================================
      // CREATE [1,112,112,3] INPUT
      // ======================================================

      final input = _createModelInput(resized);

      debugPrint('Model input created');

      // ======================================================
      // CREATE OUTPUT [1,192]
      // ======================================================

      final output = List.generate(
        1,
        (_) => List<double>.filled(embeddingSize, 0.0),
      );

      debugPrint('Running MobileFaceNet...');

      // ======================================================
      // RUN MODEL
      // ======================================================

      _interpreter!.run(input, output);

      debugPrint('MobileFaceNet inference completed');

      // ======================================================
      // GET EMBEDDING
      // ======================================================

      final embedding = List<double>.from(output[0]);

      debugPrint(
        'Embedding length: '
        '${embedding.length}',
      );

      if (embedding.isEmpty) {
        throw Exception('MobileFaceNet returned empty embedding');
      }

      // ======================================================
      // NORMALIZE EMBEDDING
      // ======================================================

      final normalized = _normalizeEmbedding(embedding);

      debugPrint('Face embedding generated successfully');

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
  // CREATE MODEL INPUT
  // ==========================================================

  List<List<List<List<double>>>> _createModelInput(img.Image image) {
    return [
      List.generate(
        inputSize,
        (y) => List.generate(inputSize, (x) {
          final pixel = image.getPixel(x, y);

          // MobileFaceNet input normalization
          //
          // 0   -> approximately -1
          // 127 -> approximately 0
          // 255 -> approximately +1

          final r = (pixel.r - 127.5) / 127.5;

          final g = (pixel.g - 127.5) / 127.5;

          final b = (pixel.b - 127.5) / 127.5;

          return [r, g, b];
        }),
      ),
    ];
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

      const double threshold = 0.65;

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

      if (bestStudent != null && bestScore >= threshold) {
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
  // CLOSE MODEL
  // ==========================================================

  void close() {
    debugPrint('Closing MobileFaceNet interpreter');

    _interpreter?.close();

    _interpreter = null;
  }
}
