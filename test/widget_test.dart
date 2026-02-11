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
import 'package:mobile_app/ml/pose_detection_service.dart';
import 'package:mobile_app/ml/step_counter_service.dart';
import 'package:mobile_app/models/pose.dart' as app_models;

class FakePoseDetectionService extends PoseDetectionService {
  @override
  Future<void> initialize() async {}

  @override
  Future<app_models.Pose> estimatePoseFromBytes(Uint8List imageBytes) async {
    return const app_models.Pose(keypoints: []);
  }

  @override
  Future<app_models.Pose> estimatePoseFromCameraImage(CameraImage image) async {
    return const app_models.Pose(keypoints: []);
  }

  @override
  Future<app_models.Pose> estimatePoseFromAsset(String assetPath) async {
    return const app_models.Pose(keypoints: []);
  }
}

class FakeStepCounterService implements StepCounterService {
  @override
  int get currentSteps => 0;

  @override
  int get dailySteps => 0;

  @override
  Stream<int> get dailyStepsStream => Stream.value(0);

  @override
  Stream<int> get stepCountStream => Stream.value(0);

  @override
  Future<void> initialize() async {}

  @override
  Future<int> getStepsForDate(DateTime date) async => 0;

  @override
  Future<Map<String, int>> getWeeklySteps() async => {};

  @override
  Future<Map<String, int>> getMonthlySteps() async => {};

  @override
  Future<void> resetDailySteps() async {}

  @override
  void dispose() {}
}

void main() {
  testWidgets('App loads home screen', (WidgetTester tester) async {
    final fakeService = FakePoseDetectionService();
    final fakeStepService = FakeStepCounterService();
    await tester.pumpWidget(
      MyApp(
        poseDetectionService: fakeService,
        stepCounterService: fakeStepService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AI Posture Analyzer'), findsOneWidget);
  });
}
