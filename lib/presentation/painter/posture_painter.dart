import 'package:flutter/material.dart';

import '../../domain/entities/posture_entity.dart';

class PosturePainter extends CustomPainter {
  PosturePainter({
    required this.keypoints,
    required this.imageSize,
  });

  final List<KeypointEntity> keypoints;
  final Size imageSize;

  // Connections for all ML Kit landmarks (31 total)
  // Based on Google ML Kit pose detection skeleton
  static const List<List<int>> _connections = [
    // Face
    [0, 1], [1, 2], [2, 3],  // Left eye
    [0, 4], [4, 5], [5, 6],  // Right eye
    [0, 7], [0, 8],          // Nose to ears
    
    // Upper body
    [9, 10],                 // Shoulders
    [9, 11], [11, 13],       // Left arm
    [10, 12], [12, 14],      // Right arm
    [13, 15], [13, 17], [13, 19],  // Left hand
    [14, 16], [14, 18], [14, 20],  // Right hand
    
    // Torso
    [9, 21], [10, 22],       // Shoulders to hips
    [21, 22],                // Hips
    
    // Lower body
    [21, 23], [23, 25],      // Left leg
    [22, 24], [24, 26],      // Right leg
    [25, 27], [25, 29],      // Left foot
    [26, 28], [26, 30],      // Right foot
  ];

  static const double _confidenceThreshold = 0.3;

  @override
  void paint(Canvas canvas, Size size) {
    if (keypoints.isEmpty) return;

    final circlePaint = Paint()
      ..color = Colors.cyanAccent
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = Colors.lightBlueAccent
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    Offset scale(KeypointEntity kp) {
      return Offset(kp.x * size.width, kp.y * size.height);
    }

    bool isVisible(KeypointEntity kp) => kp.confidence >= _confidenceThreshold;

    for (final pair in _connections) {
      if (pair[0] >= keypoints.length || pair[1] >= keypoints.length) continue;
      final kp1 = keypoints[pair[0]];
      final kp2 = keypoints[pair[1]];
      if (isVisible(kp1) && isVisible(kp2)) {
        canvas.drawLine(scale(kp1), scale(kp2), linePaint);
      }
    }

    // Draw all visible keypoints
    for (final keypoint in keypoints) {
      if (isVisible(keypoint)) {
        canvas.drawCircle(scale(keypoint), 5, circlePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant PosturePainter oldDelegate) {
    return keypoints != oldDelegate.keypoints;
  }
}
