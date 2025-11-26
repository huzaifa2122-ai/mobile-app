import 'package:flutter/material.dart';
import '../../domain/entities/posture_entity.dart';

class PosturePainter extends CustomPainter {
  final List<KeypointEntity> keypoints;
  final Size imageSize;

  PosturePainter({
    required this.keypoints,
    required this.imageSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 3.0
      ..style = PaintingStyle.fill;

    // Draw keypoints
    for (final keypoint in keypoints) {
      if (keypoint.confidence > 0.5) {
        canvas.drawCircle(
          Offset(keypoint.x * size.width, keypoint.y * size.height),
          5.0,
          paint,
        );
      }
    }

    // Draw skeleton connections (if needed)
    // This is a placeholder - implement based on your skeleton structure
  }

  @override
  bool shouldRepaint(PosturePainter oldDelegate) {
    return keypoints != oldDelegate.keypoints;
  }
}
