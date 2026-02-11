/// Represents a 2D angle calculated from three keypoints.
/// The angle is formed at the [mid] point (vertex).
/// Measured in degrees (0-180).
class JointAngle {
  final String jointName;
  final double angle; // in degrees
  final double confidence; // average confidence of the three keypoints
  final bool isValid; // true if all three keypoints have sufficient confidence

  const JointAngle({
    required this.jointName,
    required this.angle,
    required this.confidence,
    required this.isValid,
  });

  @override
  String toString() =>
      'JointAngle($jointName: ${angle.toStringAsFixed(1)}° | conf: ${(confidence * 100).toStringAsFixed(1)}%)';
}

/// Container for all key joint angles calculated from a pose.
class PoseAngles {
  final double? leftElbowAngle;
  final double? rightElbowAngle;
  final double? leftKneeAngle;
  final double? rightKneeAngle;
  final double? leftHipAngle;
  final double? rightHipAngle;
  final double? leftShoulderAngle;
  final double? rightShoulderAngle;
  final double? spineAngle; // shoulder-hip-ankle alignment (for plank/posture)
  final Map<String, JointAngle> allAngles;

  const PoseAngles({
    this.leftElbowAngle,
    this.rightElbowAngle,
    this.leftKneeAngle,
    this.rightKneeAngle,
    this.leftHipAngle,
    this.rightHipAngle,
    this.leftShoulderAngle,
    this.rightShoulderAngle,
    this.spineAngle,
    required this.allAngles,
  });

  /// Get a summary of all valid angles
  List<JointAngle> getValidAngles() {
    return allAngles.values.where((a) => a.isValid).toList();
  }

  /// Pretty-print all angles
  @override
  String toString() {
    final lines = ['PoseAngles:'];
    for (final angle in allAngles.values) {
      if (angle.isValid) {
        lines.add('  ${angle.jointName}: ${angle.angle.toStringAsFixed(1)}°');
      }
    }
    return lines.join('\n');
  }
}
