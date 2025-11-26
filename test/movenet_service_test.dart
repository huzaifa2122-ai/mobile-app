import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mobile_app/core/constants/app_constants.dart';
import 'package:mobile_app/domain/entities/posture_entity.dart';
import 'package:mobile_app/ml/movenet_service.dart';

class _FakeInterpreterWrapper implements InterpreterWrapper {
  int runCalls = 0;

  @override
  void close() {}

  @override
  void run(Object input, Object output) {
    runCalls++;
    final casted = output as List;
    for (var i = 0; i < AppConstants.movenetKeypointCount; i++) {
      casted[0][0][i][0] = 0.1 * i;
      casted[0][0][i][1] = 0.2 * i;
      casted[0][0][i][2] = 0.9;
    }
  }
}

Future<InterpreterWrapper> _fakeFactory(
  String assetPath,
  int threads,
) async {
  expect(assetPath, AppConstants.movenetModelPath);
  expect(threads, greaterThan(0));
  return _FakeInterpreterWrapper();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('MoveNetService initializes interpreter via factory', () async {
    final service = MoveNetService(interpreterFactory: _fakeFactory);
    await service.initialize();
    expect(service.isInitialized, isTrue);
  });

  test('MoveNetService parses inference output', () async {
    final service = MoveNetService(interpreterFactory: _fakeFactory);
    final image = img.Image(width: AppConstants.movenetInputSize, height: AppConstants.movenetInputSize);
    final bytes = Uint8List.fromList(img.encodePng(image));

    final keypoints = await service.estimatePoseFromBytes(bytes);
    expect(keypoints.length, AppConstants.movenetKeypointCount);
    expect(
      keypoints.every((kp) => kp is KeypointEntity && kp.confidence == 0.9),
      isTrue,
    );
  });
}

