import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart'
    as mlkit;
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:camera/camera.dart' show CameraLensDirection;

class PosePainter extends CustomPainter {
  PosePainter(
    this.poses,
    this.imageSize,
    this.rotation,
    this.cameraLensDirection,
    this.currentExercise,
  );

  final List<mlkit.Pose> poses;
  final Size imageSize;
  final InputImageRotation rotation;
  final CameraLensDirection cameraLensDirection;
  final String currentExercise;

  // Define body parts and their landmarks
  static const Map<String, List<mlkit.PoseLandmarkType>> bodyParts = {
    'head': [
      mlkit.PoseLandmarkType.nose,
      mlkit.PoseLandmarkType.leftEyeInner,
      mlkit.PoseLandmarkType.leftEye,
      mlkit.PoseLandmarkType.leftEyeOuter,
      mlkit.PoseLandmarkType.rightEyeInner,
      mlkit.PoseLandmarkType.rightEye,
      mlkit.PoseLandmarkType.rightEyeOuter,
      mlkit.PoseLandmarkType.leftEar,
      mlkit.PoseLandmarkType.rightEar,
    ],
    'torso': [
      mlkit.PoseLandmarkType.leftShoulder,
      mlkit.PoseLandmarkType.rightShoulder,
      mlkit.PoseLandmarkType.leftHip,
      mlkit.PoseLandmarkType.rightHip,
    ],
    'left_arm': [
      mlkit.PoseLandmarkType.leftShoulder,
      mlkit.PoseLandmarkType.leftElbow,
      mlkit.PoseLandmarkType.leftWrist,
    ],
    'right_arm': [
      mlkit.PoseLandmarkType.rightShoulder,
      mlkit.PoseLandmarkType.rightElbow,
      mlkit.PoseLandmarkType.rightWrist,
    ],
    'left_leg': [
      mlkit.PoseLandmarkType.leftHip,
      mlkit.PoseLandmarkType.leftKnee,
      mlkit.PoseLandmarkType.leftAnkle,
    ],
    'right_leg': [
      mlkit.PoseLandmarkType.rightHip,
      mlkit.PoseLandmarkType.rightKnee,
      mlkit.PoseLandmarkType.rightAnkle,
    ],
    'left_hand': [
      mlkit.PoseLandmarkType.leftThumb,
      mlkit.PoseLandmarkType.leftIndex,
      mlkit.PoseLandmarkType.leftPinky,
    ],
    'right_hand': [
      mlkit.PoseLandmarkType.rightThumb,
      mlkit.PoseLandmarkType.rightIndex,
      mlkit.PoseLandmarkType.rightPinky,
    ],
    'left_foot': [
      mlkit.PoseLandmarkType.leftHeel,
      mlkit.PoseLandmarkType.leftFootIndex,
    ],
    'right_foot': [
      mlkit.PoseLandmarkType.rightHeel,
      mlkit.PoseLandmarkType.rightFootIndex,
    ],
  };

  // Define active body parts for each exercise
  static const Map<String, List<String>> exerciseBodyParts = {
    'straight': ['torso', 'left_leg', 'right_leg'],
    'slouch': ['torso', 'left_leg', 'right_leg'],
    'pushup': ['torso', 'left_arm', 'right_arm', 'left_hand', 'right_hand'],
    'squat': ['torso', 'left_leg', 'right_leg', 'left_foot', 'right_foot'],
    'plank': ['torso', 'left_arm', 'right_arm', 'left_leg', 'right_leg'],
    'yoga_warrior': ['torso', 'left_arm', 'right_arm', 'left_leg', 'right_leg'],
    'yoga_tree': ['torso', 'left_leg', 'right_leg', 'left_arm'],
    'custom_x': ['torso'], // Default
  };

  Set<mlkit.PoseLandmarkType> getActiveLandmarks() {
    final activeParts = exerciseBodyParts[currentExercise] ?? ['torso'];
    final activeLandmarks = <mlkit.PoseLandmarkType>{};
    for (final part in activeParts) {
      activeLandmarks.addAll(bodyParts[part] ?? []);
    }
    return activeLandmarks;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final canvasSize = size;
    if (poses.isEmpty) return;

    final activeLandmarks = getActiveLandmarks();

    final activeLinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..color = Colors.green;

    final inactiveLinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..color = Colors.grey;

    final activeDotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.blue;

    final inactiveDotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.grey;

    for (final pose in poses) {
      // Draw keypoints
      for (final entry in pose.landmarks.entries) {
        final landmarkType = entry.key;
        final landmark = entry.value;
        if (landmark.likelihood > 0.3) {
          final point = _transform(Offset(landmark.x, landmark.y), canvasSize);
          final paint = activeLandmarks.contains(landmarkType)
              ? activeDotPaint
              : inactiveDotPaint;
          canvas.drawCircle(point, 6.0, paint);
        }
      }

      // Draw connections
      _drawConnections(
        canvas,
        pose,
        canvasSize,
        activeLinePaint,
        inactiveLinePaint,
        activeLandmarks,
      );
    }
  }

  void _drawLine(
    Canvas canvas,
    mlkit.Pose pose,
    mlkit.PoseLandmarkType type1,
    mlkit.PoseLandmarkType type2,
    Paint paint,
    Size canvasSize,
  ) {
    final landmark1 = pose.landmarks[type1];
    final landmark2 = pose.landmarks[type2];

    if (landmark1 == null || landmark2 == null) return;

    // Only draw the line if both points are visible (likelihood > 0.3)
    if (landmark1.likelihood > 0.3 && landmark2.likelihood > 0.3) {
      final point1 = _transform(Offset(landmark1.x, landmark1.y), canvasSize);
      final point2 = _transform(Offset(landmark2.x, landmark2.y), canvasSize);
      canvas.drawLine(point1, point2, paint);
    }
  }

  void _drawConnections(
    Canvas canvas,
    mlkit.Pose pose,
    Size canvasSize,
    Paint activePaint,
    Paint inactivePaint,
    Set<mlkit.PoseLandmarkType> activeLandmarks,
  ) {
    // Define pose connections (skeleton lines)
    final connections = [
      // Head
      [mlkit.PoseLandmarkType.nose, mlkit.PoseLandmarkType.leftEyeInner],
      [mlkit.PoseLandmarkType.leftEyeInner, mlkit.PoseLandmarkType.leftEye],
      [mlkit.PoseLandmarkType.leftEye, mlkit.PoseLandmarkType.leftEyeOuter],
      [mlkit.PoseLandmarkType.nose, mlkit.PoseLandmarkType.rightEyeInner],
      [mlkit.PoseLandmarkType.rightEyeInner, mlkit.PoseLandmarkType.rightEye],
      [mlkit.PoseLandmarkType.rightEye, mlkit.PoseLandmarkType.rightEyeOuter],
      [mlkit.PoseLandmarkType.leftEar, mlkit.PoseLandmarkType.leftShoulder],
      [mlkit.PoseLandmarkType.rightEar, mlkit.PoseLandmarkType.rightShoulder],
      // Shoulders
      [
        mlkit.PoseLandmarkType.leftShoulder,
        mlkit.PoseLandmarkType.rightShoulder,
      ],
      // Arms left
      [mlkit.PoseLandmarkType.leftShoulder, mlkit.PoseLandmarkType.leftElbow],
      [mlkit.PoseLandmarkType.leftElbow, mlkit.PoseLandmarkType.leftWrist],
      // Arms right
      [mlkit.PoseLandmarkType.rightShoulder, mlkit.PoseLandmarkType.rightElbow],
      [mlkit.PoseLandmarkType.rightElbow, mlkit.PoseLandmarkType.rightWrist],
      // Body
      [mlkit.PoseLandmarkType.leftShoulder, mlkit.PoseLandmarkType.leftHip],
      [mlkit.PoseLandmarkType.rightShoulder, mlkit.PoseLandmarkType.rightHip],
      [mlkit.PoseLandmarkType.leftHip, mlkit.PoseLandmarkType.rightHip],
      // Legs left
      [mlkit.PoseLandmarkType.leftHip, mlkit.PoseLandmarkType.leftKnee],
      [mlkit.PoseLandmarkType.leftKnee, mlkit.PoseLandmarkType.leftAnkle],
      // Legs right
      [mlkit.PoseLandmarkType.rightHip, mlkit.PoseLandmarkType.rightKnee],
      [mlkit.PoseLandmarkType.rightKnee, mlkit.PoseLandmarkType.rightAnkle],
      // Hands left
      [mlkit.PoseLandmarkType.leftWrist, mlkit.PoseLandmarkType.leftThumb],
      [mlkit.PoseLandmarkType.leftWrist, mlkit.PoseLandmarkType.leftIndex],
      [mlkit.PoseLandmarkType.leftWrist, mlkit.PoseLandmarkType.leftPinky],
      // Hands right
      [mlkit.PoseLandmarkType.rightWrist, mlkit.PoseLandmarkType.rightThumb],
      [mlkit.PoseLandmarkType.rightWrist, mlkit.PoseLandmarkType.rightIndex],
      [mlkit.PoseLandmarkType.rightWrist, mlkit.PoseLandmarkType.rightPinky],
      // Feet left
      [mlkit.PoseLandmarkType.leftAnkle, mlkit.PoseLandmarkType.leftHeel],
      [mlkit.PoseLandmarkType.leftAnkle, mlkit.PoseLandmarkType.leftFootIndex],
      // Feet right
      [mlkit.PoseLandmarkType.rightAnkle, mlkit.PoseLandmarkType.rightHeel],
      [
        mlkit.PoseLandmarkType.rightAnkle,
        mlkit.PoseLandmarkType.rightFootIndex,
      ],
    ];

    for (final connection in connections) {
      final isActive =
          activeLandmarks.contains(connection[0]) &&
          activeLandmarks.contains(connection[1]);
      final paint = isActive ? activePaint : inactivePaint;
      _drawLine(canvas, pose, connection[0], connection[1], paint, canvasSize);
    }
  }

  Offset _transform(Offset point, Size canvasSize) {
    // Calculate scale factors for x and y
    final scaleX = canvasSize.width / imageSize.width;
    final scaleY = canvasSize.height / imageSize.height;

    // Apply scale
    var x = point.dx * scaleX;
    var y = point.dy * scaleY;

    // Flip x if using front camera
    if (cameraLensDirection == CameraLensDirection.front) {
      x = canvasSize.width - x;
    }

    return Offset(x, y);
  }

  @override
  bool shouldRepaint(covariant PosePainter oldDelegate) {
    return oldDelegate.imageSize != imageSize ||
        oldDelegate.poses != poses ||
        oldDelegate.rotation != rotation ||
        oldDelegate.cameraLensDirection != cameraLensDirection ||
        oldDelegate.currentExercise != currentExercise;
  }
}

extension ScalePoint on Offset {
  Offset scale(double scaleX, double scaleY) {
    return Offset(dx * scaleX, dy * scaleY);
  }
}
