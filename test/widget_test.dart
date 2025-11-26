// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'dart:typed_data';
import 'package:camera/camera.dart';

import 'package:mobile_app/main.dart';
import 'package:mobile_app/ml/movenet_service.dart';
import 'package:mobile_app/domain/entities/posture_entity.dart';

class FakeMoveNetService extends MoveNetService {
  @override
  Future<void> initialize() async {}

  @override
  Future<List<KeypointEntity>> estimatePoseFromBytes(Uint8List imageBytes) async {
    return const [];
  }

  @override
  Future<List<KeypointEntity>> estimatePoseFromCameraImage(CameraImage image) async {
    return const [];
  }
}

void main() {
  testWidgets('App loads home screen', (WidgetTester tester) async {
    final fakeService = FakeMoveNetService();
    await tester.pumpWidget(MyApp(moveNetService: fakeService));
    await tester.pumpAndSettle();

    expect(find.text('AI Posture Analyzer'), findsOneWidget);
  });
}
