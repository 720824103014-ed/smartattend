import 'dart:convert';
import 'dart:io';

import 'package:face_detection_tflite/face_detection_tflite.dart' as face_tflite;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import 'face_embedding_service.dart';
import 'tools/face_dataset_evaluator.dart';

/// Run with:
///   flutter run -d windows -t lib/main_eval.dart --dart-define=EVAL_DIR=C:\path\to\consented_set
///
/// Runs the exact production ArcFace preprocessing, quality gates, and
/// detector on a consented photo directory and writes `eval_report.json`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const evalDirPath = String.fromEnvironment('EVAL_DIR', defaultValue: '');
  if (evalDirPath.isEmpty) {
    debugPrint(
      'Pass --dart-define=EVAL_DIR=C:\\path\\to\\consented_dataset to evaluate.',
    );
    exit(2);
  }

  final dir = Directory(evalDirPath);
  if (!dir.existsSync()) {
    debugPrint('Dataset directory not found: $evalDirPath');
    exit(2);
  }

  final embeddingService = FaceEmbeddingService();
  final detector = await face_tflite.FaceDetector.create(
    model: face_tflite.FaceDetectionModel.frontCamera,
    minFaceSize: 0.12,
  );

  try {
    final report = await FaceDatasetEvaluator.evaluateDirectory(
      datasetDir: dir,
      embeddingService: embeddingService,
      detector: detector,
      onProgress: (msg) => debugPrint('[EVAL] $msg'),
    );
    debugPrint(report.formatSummary());

    final outFile = File(p.join(dir.path, 'eval_report.json'));
    await FaceDatasetEvaluator.writeJsonReport(report, outFile);
    debugPrint('Saved JSON report to: ${outFile.path}');

    final rec = report.recommended;
    final recCfgFile = File(p.join(dir.path, 'recommended_biometric_config.json'));
    await recCfgFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert({
        'verified_threshold': rec.verifiedThreshold,
        'single_candidate_threshold':
            rec.verifiedThreshold + 0.04 > 0.95 ? 0.95 : rec.verifiedThreshold + 0.04,
        'ambiguous_floor':
            rec.verifiedThreshold - 0.14 < 0.30 ? 0.30 : rec.verifiedThreshold - 0.14,
        'min_margin': rec.minMargin,
        'required_consecutive_frames': 3,
        'calibrated_on_dataset': true,
        'calibration_notes':
            'Calibrated on ${report.genuineProbeCount} genuine + ${report.impostorProbeCount} impostor probes: '
            'FAR=${(rec.falseAcceptRate * 100).toStringAsFixed(2)}%, '
            'FRR=${(rec.falseRejectRate * 100).toStringAsFixed(2)}%',
      }),
    );
    debugPrint('Saved recommended server config to: ${recCfgFile.path}');
  } finally {
    detector.dispose();
    embeddingService.close();
  }
  exit(0);
}
