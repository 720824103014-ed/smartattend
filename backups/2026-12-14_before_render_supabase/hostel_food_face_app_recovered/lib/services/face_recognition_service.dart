import 'package:flutter/foundation.dart';
import 'package:flutter_litert/flutter_litert.dart';

class FaceRecognitionService {
  Interpreter? _interpreter;

  Future<void> initialize() async {
    try {
      _interpreter = await Interpreter.fromAsset(
        'assets/models/mobilefacenet.tflite',
      );

      debugPrint('MobileFaceNet loaded successfully.');
      debugPrint('Input shape: ${_interpreter!.getInputTensor(0).shape}');
      debugPrint('Input type: ${_interpreter!.getInputTensor(0).type}');
      debugPrint('Output shape: ${_interpreter!.getOutputTensor(0).shape}');
      debugPrint('Output type: ${_interpreter!.getOutputTensor(0).type}');
    } catch (e) {
      debugPrint('Failed to load MobileFaceNet: $e');
      rethrow;
    }
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
