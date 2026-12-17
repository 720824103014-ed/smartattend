import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_food_face_app/database/app_database.dart';
import 'package:hostel_food_face_app/face_embedding_service.dart';
import 'package:hostel_food_face_app/tools/face_dataset_evaluator.dart';
import 'package:image/image.dart' as img;

img.Image _buildRichFaceLikeImage({
  int width = 112,
  int height = 112,
  int shiftX = 0,
  double brightnessScale = 1.0,
  double brightnessOffset = 0.0,
}) {
  final out = img.Image(width: width, height: height);
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      final sx = x + shiftX;
      // High-contrast facial structure proxy (eyes at y~48, nose/mouth features)
      double base = 135.0 + 35.0 * sin(sx * 0.27) * cos(y * 0.23);
      if (y >= 42 && y <= 58 && ((sx >= 26 && sx <= 46) || (sx >= 64 && sx <= 84))) {
        base -= 65.0; // Eye contrast band
      }
      if (y >= 72 && y <= 94 && sx >= 34 && sx <= 78) {
        base += (y % 4 == 0 ? -45.0 : 25.0); // Mouth/lower-face texture
      }
      final v = (base * brightnessScale + brightnessOffset).round().clamp(0, 255);
      out.setPixelRgb(x, y, v, (v * 0.94).round().clamp(0, 255), (v * 0.88).round().clamp(0, 255));
    }
  }
  return out;
}

void main() {
  test('ArcFace-only matcher ignores 192-d legacy templates without deleting and tracks re-enrolment', () {
    final service = FaceEmbeddingService();
    List<double> vec(int dim, int hotIdx) {
      final v = List<double>.filled(dim, 0.0);
      v[hotIdx] = 1.0;
      return FaceEmbeddingService.l2Normalize(v);
    }

    final arcStudent = {
      'student_uuid': 'arc-1',
      'name': 'Arc Student',
      'is_active': true,
      'arcface_embeddings': [vec(128, 3)],
    };
    final legacyOnlyStudent = {
      'student_uuid': 'legacy-1',
      'name': 'Legacy 192 Student',
      'is_active': true,
      'arcface_embeddings': <List<double>>[],
      'legacy_embedding': vec(192, 0),
      'embedding': vec(192, 0),
    };

    // Matching against mixed cohort: 192-d legacy student is skipped safely,
    // counted in needsReenrollmentCount, and single 128-d ArcFace still matches when >= 0.87.
    final res = service.matchEmbedding3Outcome(
      liveEmbedding: vec(128, 3),
      candidates: [arcStudent, legacyOnlyStudent],
    );
    expect(res.decision, MatchDecision.verified);
    expect(res.matchedStudent?['student_uuid'], 'arc-1');
    expect(res.arcFaceCandidateCount, 1);
    expect(res.needsReenrollmentCount, 1);

    // Query for legacy-only gallery returns unknown and prompts re-enrolment
    final legacyOnlyRes = service.matchEmbedding3Outcome(
      liveEmbedding: vec(128, 3),
      candidates: [legacyOnlyStudent],
    );
    expect(legacyOnlyRes.decision, MatchDecision.unknown);
    expect(legacyOnlyRes.matchedStudent, isNull);
    expect(legacyOnlyRes.needsReenrollmentCount, 1);
    service.close();
  });

  test('Strict threshold, single-gallery threshold, and second-best margin are enforced', () {
    final service = FaceEmbeddingService();
    List<double> u(int idx, [double idx2Weight = 0.0, int idx2 = 1]) {
      final v = List<double>.filled(128, 0.0);
      v[idx] = 1.0;
      if (idx2Weight != 0.0) v[idx2] = idx2Weight;
      return FaceEmbeddingService.l2Normalize(v);
    }

    final stuA = {
      'student_uuid': 'a',
      'name': 'Alice',
      'is_active': true,
      'arcface_embeddings': [u(0)],
    };
    final stuB = {
      'student_uuid': 'b',
      'name': 'Bob',
      'is_active': true,
      'arcface_embeddings': [u(1)],
    };

    // Score 0.78 with only 1 ArcFace candidate (< singleCandidateThreshold 0.87) -> ambiguous!
    final singleWeak = service.matchEmbedding3Outcome(
      liveEmbedding: u(0, 0.80, 10), // 1 / sqrt(1 + 0.80^2) = 0.781
      candidates: [stuA],
    );
    expect(singleWeak.decision, MatchDecision.ambiguous);
    expect(singleWeak.matchedStudent, isNull);

    // Score 0.80 (< verifiedThreshold 0.83) with 2 candidates even with huge margin -> ambiguous!
    final multiBelowThreshold = service.matchEmbedding3Outcome(
      liveEmbedding: u(0, 0.75, 10), // 1 / sqrt(1 + 0.75^2) = 0.800
      candidates: [stuA, stuB],
    );
    expect(multiBelowThreshold.decision, MatchDecision.ambiguous);
    expect(multiBelowThreshold.matchedStudent, isNull);

    // Score >= ambiguousFloor with 2nd best close enough that margin < 0.10 -> ambiguous!
    final closePair = [0.74, 0.67] + List<double>.filled(126, 0.0);
    final normClose = FaceEmbeddingService.l2Normalize(closePair);
    final closeRes = service.matchEmbedding3Outcome(
      liveEmbedding: normClose,
      candidates: [stuA, stuB],
    );
    expect(closeRes.decision, MatchDecision.ambiguous);
    expect(closeRes.matchedStudent, isNull);

    // Score >= 0.83 and margin >= 0.10 -> verified!
    final clearPair = [0.88, 0.47] + List<double>.filled(126, 0.0);
    final clearRes = service.matchEmbedding3Outcome(
      liveEmbedding: FaceEmbeddingService.l2Normalize(clearPair),
      candidates: [stuA, stuB],
    );
    expect(clearRes.decision, MatchDecision.verified);
    expect(clearRes.matchedStudent?['student_uuid'], 'a');
    service.close();
  });

  test('ConsecutiveMatchTracker requires 3 agreeing frames and resets on candidate change', () {
    final tracker = ConsecutiveMatchTracker(requiredFrames: 3);
    final stuA = {'student_uuid': 'a', 'name': 'Alice'};
    final stuB = {'student_uuid': 'b', 'name': 'Bob'};

    expect(
      tracker.recordMatch(studentUuid: 'a', student: stuA, score: 0.80, margin: 0.20),
      isNull,
    );
    expect(tracker.currentCount, 1);
    expect(
      tracker.recordMatch(studentUuid: 'a', student: stuA, score: 0.82, margin: 0.22),
      isNull,
    );
    expect(tracker.currentCount, 2);

    // Switching student resets streak to 1 instead of accepting
    expect(
      tracker.recordMatch(studentUuid: 'b', student: stuB, score: 0.79, margin: 0.15),
      isNull,
    );
    expect(tracker.currentCount, 1);

    expect(
      tracker.recordMatch(studentUuid: 'b', student: stuB, score: 0.81, margin: 0.18),
      isNull,
    );
    final confirmed = tracker.recordMatch(
      studentUuid: 'b',
      student: stuB,
      score: 0.83,
      margin: 0.19,
    );
    expect(confirmed, isNotNull);
    expect(confirmed!.student['student_uuid'], 'b');
    expect(confirmed.avgScore, closeTo(0.81, 1e-6));
  });

  test('Sharpness Laplacian variance separates sharp vs Gaussian-blurred crops', () {
    final sharp = _buildRichFaceLikeImage();
    final blurred = img.gaussianBlur(img.Image.from(sharp), radius: 5);

    final sharpVar = FacePreprocessor.computeLaplacianVariance(
      sharp,
      x0: 16,
      y0: 16,
      x1: 96,
      y1: 96,
    );
    final blurVar = FacePreprocessor.computeLaplacianVariance(
      blurred,
      x0: 16,
      y0: 16,
      x1: 96,
      y1: 96,
    );

    expect(sharpVar, greaterThan(FaceQualityConfig.standard.minSharpnessLaplacianVar));
    expect(blurVar, lessThan(FaceQualityConfig.standard.minSharpnessLaplacianVar));
  });

  test('LivenessChecker rejects frozen photos, glare, and LCD moire, passes subtle natural motion', () {
    Uint8List sampleGrid(img.Image im) {
      final grid = Uint8List(20 * 20);
      int idx = 0;
      for (int gy = 0; gy < 20; gy++) {
        for (int gx = 0; gx < 20; gx++) {
          final px = im.getPixel(16 + gx * 4, 16 + gy * 4);
          grid[idx++] = (0.299 * px.r + 0.587 * px.g + 0.114 * px.b).round().clamp(0, 255);
        }
      }
      return grid;
    }

    final im1 = _buildRichFaceLikeImage(shiftX: 0);
    final im2 = _buildRichFaceLikeImage(shiftX: 2);
    final im3 = _buildRichFaceLikeImage(shiftX: 4);

    // 1. Frozen / identical photo frames
    final staticGrid = sampleGrid(im1);
    final frozen = [
      FrameLivenessFeatures(
        alignedLumaDownsampled: staticGrid,
        eyeCenterX: 100,
        eyeCenterY: 100,
        noseX: 100,
        noseY: 120,
        eyeDistancePx: 50,
        glareFraction: 0.0,
        moireRatio: 0.8,
      ),
      FrameLivenessFeatures(
        alignedLumaDownsampled: staticGrid,
        eyeCenterX: 100,
        eyeCenterY: 100,
        noseX: 100,
        noseY: 120,
        eyeDistancePx: 50,
        glareFraction: 0.0,
        moireRatio: 0.8,
      ),
    ];
    expect(LivenessChecker.verifyBurstLiveness(frozen).isLive, isFalse);

    // 2. High glare screen reflection
    final glareRes = LivenessChecker.verifySingleFrameArtifacts(
      FrameLivenessFeatures(
        alignedLumaDownsampled: staticGrid,
        eyeCenterX: 100,
        eyeCenterY: 100,
        noseX: 100,
        noseY: 120,
        eyeDistancePx: 50,
        glareFraction: 0.30,
        moireRatio: 0.8,
      ),
    );
    expect(glareRes.isLive, isFalse);

    // 3. Alternating LCD moire pattern
    final moireImg = img.Image(width: 112, height: 112);
    for (int y = 0; y < 112; y++) {
      for (int x = 0; x < 112; x++) {
        final v = (x.isEven ? 220 : 40);
        moireImg.setPixelRgb(x, y, v, v, v);
      }
    }
    int sat = 0, tot = 0;
    double alt = 0, grad = 0;
    for (int y = 16; y < 96; y++) {
      for (int x = 16; x < 94; x++) {
        final p0 = moireImg.getPixel(x, y).r.toDouble();
        final p1 = moireImg.getPixel(x + 1, y).r.toDouble();
        final p2 = moireImg.getPixel(x + 2, y).r.toDouble();
        alt += (p0 - 2 * p1 + p2).abs();
        grad += (p2 - p0).abs();
        tot++;
        if (p0 > 246) sat++;
      }
    }
    final moireRes = LivenessChecker.verifySingleFrameArtifacts(
      FrameLivenessFeatures(
        alignedLumaDownsampled: sampleGrid(moireImg),
        eyeCenterX: 100,
        eyeCenterY: 100,
        noseX: 100,
        noseY: 120,
        eyeDistancePx: 50,
        glareFraction: sat / tot,
        moireRatio: alt / max(1e-3, grad),
      ),
    );
    expect(moireRes.isLive, isFalse);

    // 4. Natural micro-motion passes
    final live = [
      FrameLivenessFeatures(
        alignedLumaDownsampled: sampleGrid(im1),
        eyeCenterX: 100,
        eyeCenterY: 100,
        noseX: 100,
        noseY: 120,
        eyeDistancePx: 50,
        glareFraction: 0.01,
        moireRatio: 0.7,
      ),
      FrameLivenessFeatures(
        alignedLumaDownsampled: sampleGrid(im2),
        eyeCenterX: 101.5,
        eyeCenterY: 100.5,
        noseX: 101.8,
        noseY: 120.4,
        eyeDistancePx: 50,
        glareFraction: 0.01,
        moireRatio: 0.7,
      ),
      FrameLivenessFeatures(
        alignedLumaDownsampled: sampleGrid(im3),
        eyeCenterX: 103.0,
        eyeCenterY: 101.0,
        noseX: 103.1,
        noseY: 120.8,
        eyeDistancePx: 50,
        glareFraction: 0.01,
        moireRatio: 0.7,
      ),
    ];
    expect(LivenessChecker.verifyBurstLiveness(live).isLive, isTrue);
  });

  test('Canonical byte preprocessor produces upright canonical RGB consistently', () {
    final im = _buildRichFaceLikeImage(width: 160, height: 120);
    final jpgBytes = Uint8List.fromList(img.encodeJpg(im, quality: 95));
    final canonical = FacePreprocessor.canonicalizeImageBytes(jpgBytes);
    expect(canonical, isNotNull);
    expect(canonical!.uprightRgb.width, 160);
    expect(canonical.uprightRgb.height, 120);
    expect(canonical.canonicalBytes.isNotEmpty, isTrue);
  });

  test('FaceDatasetEvaluator computes FAR/FRR and selects zero-FAR operating point', () {
    final samples = [
      const ProbeEvaluationSample(
        filePath: 'p1.jpg',
        trueIdentity: 's1',
        acceptedByQuality: true,
        bestScore: 0.78,
        secondBestScore: 0.50,
        margin: 0.28,
        predictedIdentity: 's1',
      ),
      const ProbeEvaluationSample(
        filePath: 'p2.jpg',
        trueIdentity: 's2',
        acceptedByQuality: true,
        bestScore: 0.62,
        secondBestScore: 0.45,
        margin: 0.17,
        predictedIdentity: 's2',
      ),
      const ProbeEvaluationSample(
        filePath: 'imp1.jpg',
        trueIdentity: '__impostor__',
        acceptedByQuality: true,
        bestScore: 0.59,
        secondBestScore: 0.41,
        margin: 0.18,
        predictedIdentity: 's1',
      ),
    ];

    final sweep = FaceDatasetEvaluator.computeThresholdSweep(
      samples: samples,
      thresholds: [0.56, 0.62, 0.70],
      margins: [0.08, 0.12],
    );
    final rec = FaceDatasetEvaluator.pickStrictOperatingPoint(sweep);
    expect(rec.falseAcceptRate, 0.0);
    expect(rec.verifiedThreshold, greaterThanOrEqualTo(0.62));
  });

  test('Biometric configs parse cleanly from synced server JSON', () {
    final match = FaceMatchConfig.fromJson({
      'verified_threshold': 0.69,
      'single_candidate_threshold': 0.73,
      'ambiguous_floor': 0.51,
      'min_margin': 0.12,
      'required_consecutive_frames': 4,
      'calibrated_on_dataset': true,
      'calibration_notes': 'FAR=0.0%, FRR=1.2%',
    });
    expect(match.verifiedThreshold, 0.69);
    expect(match.singleCandidateThreshold, 0.73);
    expect(match.ambiguousFloor, 0.51);
    expect(match.minMargin, 0.12);
    expect(match.requiredConsecutiveFrames, 4);
    expect(match.calibratedOnDataset, isTrue);

    final quality = FaceQualityConfig.fromJson({'min_sharpness_laplacian_var': 24.0});
    expect(quality.minSharpnessLaplacianVar, 24.0);

    final live = LivenessConfig.fromJson({'min_temporal_mad': 0.9, 'max_glare_fraction': 0.15});
    expect(live.minTemporalMad, 0.9);
    expect(live.maxGlareFraction, 0.15);

    // Old uncalibrated 0.64 server config upgrades cleanly to 0.83 / 0.87 floor
    final uncalibratedLegacy = FaceMatchConfig.fromJson({
      'verified_threshold': 0.64,
      'single_candidate_threshold': 0.68,
      'calibrated_on_dataset': false,
    });
    expect(uncalibratedLegacy.verifiedThreshold, 0.83);
    expect(uncalibratedLegacy.singleCandidateThreshold, 0.87);
  });

  test('Disposable local SQLite AppDatabase blocks duplicate meals & settles synced rows', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => db.close());

    await db.insertStudent(
      StudentsCompanion.insert(
        studentUuid: 'stu-1',
        name: 'Test Student',
        rollNumber: 'ROLL-1',
        embedding: Value(jsonEncode({
          'arcface': [List<double>.filled(128, 0.08)],
          'legacy': List<double>.filled(192, 0.05),
        })),
      ),
    );

    final firstInsert = await db.insertMealLog(
      MealLogsCompanion.insert(
        attendanceUuid: const Value('att-1'),
        studentUuid: 'stu-1',
        name: 'Test Student',
        rollNumber: 'ROLL-1',
        meal: 'Lunch',
        date: '2026-12-14',
        timestamp: DateTime.utc(2026, 12, 14, 12, 0),
        isSynced: const Value(false),
      ),
    );
    expect(firstInsert, greaterThan(0));

    // Duplicate primary key (studentUuid, date, meal) returns 0 and is ignored
    final dupInsert = await db.insertMealLog(
      MealLogsCompanion.insert(
        attendanceUuid: const Value('att-2'),
        studentUuid: 'stu-1',
        name: 'Test Student',
        rollNumber: 'ROLL-1',
        meal: 'Lunch',
        date: '2026-12-14',
        timestamp: DateTime.utc(2026, 12, 14, 12, 5),
        isSynced: const Value(false),
      ),
    );
    expect(dupInsert, 0);
    expect(await db.countUnsyncedMealLogs(), 1);

    // Server bundle brings down synced entry -> existing local row marks isSynced=true
    await db.upsertSyncedMealLogs([
      MealLogsCompanion.insert(
        attendanceUuid: const Value('att-server'),
        studentUuid: 'stu-1',
        name: 'Test Student',
        rollNumber: 'ROLL-1',
        meal: 'Lunch',
        date: '2026-12-14',
        timestamp: DateTime.utc(2026, 12, 14, 12, 0),
        isSynced: const Value(true),
      ),
    ]);
    expect(await db.countUnsyncedMealLogs(), 0);
  });

  test('FastArcFaceGallery matches 5,000 students (25,000 templates) cleanly in milliseconds', () {
    final service = FaceEmbeddingService();
    final rng = Random(42);
    final candidates = <Map<String, dynamic>>[];

    List<double> randUnit() {
      final v = List<double>.generate(128, (_) => rng.nextDouble() * 2.0 - 1.0);
      return FaceEmbeddingService.l2Normalize(v);
    }

    for (int i = 0; i < 4999; i++) {
      final base = randUnit();
      candidates.add({
        'student_uuid': 'stu-$i',
        'name': 'Student $i',
        'is_active': true,
        'arcface_embeddings': List.generate(5, (_) => base),
      });
    }

    final targetVec = List<double>.filled(128, 0.0)..[7] = 1.0;
    candidates.add({
      'student_uuid': 'stu-target',
      'name': 'Target Student',
      'is_active': true,
      'arcface_embeddings': [targetVec, targetVec, targetVec, targetVec, targetVec],
    });

    final gallery = FastArcFaceGallery.fromMaps(candidates);
    expect(gallery.arcFaceCandidateCount, 5000);
    expect(gallery.totalTemplateCount, 25000);

    final probe = List<double>.filled(128, 0.0)
      ..[7] = 0.99
      ..[8] = 0.14;
    final sw = Stopwatch()..start();
    final res = service.matchEmbeddingFast(
      liveEmbedding: FaceEmbeddingService.l2Normalize(probe),
      gallery: gallery,
      verifiedThreshold: 0.83,
      singleCandidateThreshold: 0.87,
      minMargin: 0.10,
    );
    sw.stop();

    expect(res.decision, MatchDecision.verified);
    expect(res.matchedStudent?['student_uuid'], 'stu-target');
    expect(res.arcFaceCandidateCount, 5000);
    expect(sw.elapsedMilliseconds, lessThan(250));
    service.close();
  });

  test('CanonicalFrame lazily provides tightly packed BGR bytes without PNG compression', () {
    final sample = _buildRichFaceLikeImage(width: 64, height: 48);
    final jpg = Uint8List.fromList(img.encodeJpg(sample, quality: 92));
    final canonical = FacePreprocessor.canonicalizeImageBytes(jpg);
    expect(canonical, isNotNull);
    expect(canonical!.bgrBytes.length, 64 * 48 * 3);
    expect(canonical.rgbBytes.length, 64 * 48 * 3);
  });
}
