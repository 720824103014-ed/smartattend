import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_food_face_app/face_embedding_service.dart';
import 'package:image/image.dart' as img;

void main() {
  test('ArcFace MobileFaceNet TFLite loads and outputs normalized 128-d embeddings', () async {
    const arcFacePath = 'assets/models/arcface_mobilefacenet.tflite';
    const legacyPath = 'assets/models/mobilefacenet.tflite';

    expect(File(arcFacePath).existsSync(), isTrue);
    expect(File(legacyPath).existsSync(), isTrue);

    final service = FaceEmbeddingService();
    await service.loadArcFaceModel(modelFilePath: arcFacePath);

    // Build two distinct 112x112 RGB face-like test patterns
    final imgA = img.Image(width: 112, height: 112);
    final imgB = img.Image(width: 112, height: 112);
    for (int y = 0; y < 112; y++) {
      for (int x = 0; x < 112; x++) {
        imgA.setPixelRgb(x, y, (x * 2) % 256, (y * 2) % 256, ((x + y) * 2) % 256);
        imgB.setPixelRgb(x, y, ((111 - x) * 3) % 256, (y * 5) % 256, (x * 7) % 256);
      }
    }

    final embA1 = service.getArcFaceEmbeddingFromImage(imgA);
    final embA2 = service.getArcFaceEmbeddingFromImage(imgA);
    final embB = service.getArcFaceEmbeddingFromImage(imgB);

    expect(embA1, isNotNull);
    expect(embA2, isNotNull);
    expect(embB, isNotNull);
    expect(embA1!.length, 128);
    expect(embB!.length, 128);

    final normA = sqrt(embA1.fold<double>(0.0, (s, v) => s + v * v));
    expect((normA - 1.0).abs(), lessThan(1e-4));

    final sameSim = service.cosineSimilarity(embA1, embA2!);
    final diffSim = service.cosineSimilarity(embA1, embB);

    expect(sameSim, greaterThan(0.9999));
    expect(diffSim, lessThan(0.99));

    service.close();
  });

  test('matchEmbedding3Outcome enforces Verified, Ambiguous (margin/low-score), and Unknown', () {
    final service = FaceEmbeddingService();
    List<double> unitVec(int dominantIdx, [double secondary = 0.0]) {
      final v = List<double>.filled(128, 0.0);
      v[dominantIdx] = 1.0;
      if (secondary != 0.0) {
        v[(dominantIdx + 1) % 128] = secondary;
      }
      return FaceEmbeddingService.l2Normalize(v);
    }

    final stuA = {
      'student_uuid': 'stu-a',
      'name': 'Student A',
      'is_active': true,
      'arcface_embeddings': [unitVec(0), unitVec(0, 0.02)],
    };
    final stuB = {
      'student_uuid': 'stu-b',
      'name': 'Student B',
      'is_active': true,
      'arcface_embeddings': [unitVec(1)],
    };

    // 1. Clear Verified match (best ~1.0, second ~0.0, margin ~1.0 >= 0.08)
    final verified = service.matchEmbedding3Outcome(
      liveEmbedding: unitVec(0, 0.05),
      candidates: [stuA, stuB],
    );
    expect(verified.decision, MatchDecision.verified);
    expect(verified.matchedStudent?['student_uuid'], 'stu-a');

    // 2. Ambiguous due to small margin between two distinct students
    final closeMix = List<double>.filled(128, 0.0);
    closeMix[0] = 0.71;
    closeMix[1] = 0.70;
    final ambiguousMargin = service.matchEmbedding3Outcome(
      liveEmbedding: FaceEmbeddingService.l2Normalize(closeMix),
      candidates: [stuA, stuB],
    );
    expect(ambiguousMargin.decision, MatchDecision.ambiguous);
    expect(ambiguousMargin.matchedStudent, isNull);

    // 3. Unknown person (orthogonal to all templates)
    final unknown = service.matchEmbedding3Outcome(
      liveEmbedding: unitVec(50),
      candidates: [stuA, stuB],
    );
    expect(unknown.decision, MatchDecision.unknown);
    expect(unknown.matchedStudent, isNull);

    service.close();
  });
}
