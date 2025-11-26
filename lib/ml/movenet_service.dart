import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../core/constants/app_constants.dart';
import '../domain/entities/posture_entity.dart';
import '../utils/image_utils.dart';

typedef InterpreterFactory = Future<InterpreterWrapper> Function(
  String assetPath,
  int threads,
);

/// MoveNetService encapsulates loading the MoveNet model and running
/// single-pose inference on both static images and live camera frames.
class MoveNetService {
  MoveNetService({InterpreterFactory? interpreterFactory})
      : _interpreterFactory =
            interpreterFactory ?? _defaultInterpreterFactory;

  final InterpreterFactory _interpreterFactory;
  InterpreterWrapper? _interpreter;
  bool _isInitialized = false;
  final int _inferenceThreads = 2;

  /// Ensures the MoveNet interpreter is ready to receive requests.
  Future<void> initialize() async {
    if (_isInitialized) return;

    _interpreter = await _interpreterFactory(
      AppConstants.movenetModelPath,
      _inferenceThreads,
    );

    _isInitialized = true;
  }

  bool get isInitialized => _isInitialized;

  Future<List<KeypointEntity>> estimatePoseFromBytes(Uint8List imageBytes) async {
    await initialize();
    final decoded = ImageUtils.decodeImage(imageBytes);
    if (decoded == null) {
      throw Exception('Unable to decode image bytes for MoveNet.');
    }

    final input = ImageUtils.imageToInputTensor(
      decoded,
      AppConstants.movenetInputSize,
    );
    final rawOutput = _runInference(input);
    return _parseOutput(rawOutput);
  }

  Future<List<KeypointEntity>> estimatePoseFromAsset(String assetPath) async {
    final bytes = await ImageUtils.loadAssetBytes(assetPath);
    return estimatePoseFromBytes(bytes);
  }

  Future<List<KeypointEntity>> estimatePoseFromCameraImage(
    CameraImage image,
  ) async {
    await initialize();
    final converted = ImageUtils.convertCameraImage(image);
    final input = ImageUtils.imageToInputTensor(
      converted,
      AppConstants.movenetInputSize,
    );
    final rawOutput = _runInference(input);
    return _parseOutput(rawOutput);
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
  }

  List<List<List<List<double>>>> _runInference(
    List<List<List<List<double>>>> input,
  ) {
    if (_interpreter == null) {
      throw Exception('MoveNet interpreter is not initialized.');
    }

    final output = List.generate(
      1,
      (_) => List.generate(
        1,
        (_) => List.generate(
          AppConstants.movenetKeypointCount,
          (_) => List.filled(3, 0.0),
        ),
      ),
    );

    _interpreter!.run(input, output);
    return output;
  }

  List<KeypointEntity> _parseOutput(List<List<List<List<double>>>> output) {
    if (output.isEmpty || output.first.isEmpty) {
      return const [];
    }

    final keypoints = output[0][0];

    return List<KeypointEntity>.generate(
      AppConstants.movenetKeypointCount,
      (index) {
        final kp = keypoints[index];
        final y = kp[0];
        final x = kp[1];
        final confidence = kp[2];
        return KeypointEntity(
          index: index,
          x: x,
          y: y,
          confidence: confidence,
        );
      },
    );
  }
}

abstract class InterpreterWrapper {
  void run(Object input, Object output);
  void close();
}

Future<InterpreterWrapper> _defaultInterpreterFactory(
  String assetPath,
  int threads,
) async {
  final options = InterpreterOptions()..threads = threads;
  final interpreter = await Interpreter.fromAsset(
    assetPath,
    options: options,
  );
  return _TFLiteInterpreterWrapper(interpreter);
}

class _TFLiteInterpreterWrapper implements InterpreterWrapper {
  _TFLiteInterpreterWrapper(this._interpreter);
  final Interpreter _interpreter;

  @override
  void close() => _interpreter.close();

  @override
  void run(Object input, Object output) {
    _interpreter.run(input, output);
  }
}

