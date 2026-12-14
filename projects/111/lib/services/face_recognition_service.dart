import 'package:flutter_litert/flutter_litert.dart';

class FaceRecognitionService {
  Interpreter? _interpreter;

  Future<void> initialize() async {
    try {
      _interpreter = await Interpreter.fromAsset(
        'assets/models/mobilefacenet.tflite',
      );

      print('MobileFaceNet loaded successfully.');

      print('Input shape: ${_interpreter!.getInputTensor(0).shape}');
      print('Input type: ${_interpreter!.getInputTensor(0).type}');

      print('Output shape: ${_interpreter!.getOutputTensor(0).shape}');
      print('Output type: ${_interpreter!.getOutputTensor(0).type}');
    } catch (e) {
      print('Failed to load MobileFaceNet: $e');
      rethrow;
    }
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
