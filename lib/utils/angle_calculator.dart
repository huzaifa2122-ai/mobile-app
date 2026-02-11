import 'dart:math';
import '../models/keypoint.dart';
import '../models/joint_angle.dart';

/// Utility class for calculating joint angles from keypoints.
/// Uses vector math to compute angles between three points.
class AngleCalculator {
  /// Confidence threshold below which keypoints are considered invalid
  static const double confidenceThreshold = 0.3;

  /// Calculate the angle at the vertex (mid-point) formed by three keypoints.
  /// Returns angle in degrees (0-180).
  /// Formula: angle = acos((v1 · v2) / (|v1| * |v2|)) converted to degrees
  static double calculateAngle(Keypoint start, Keypoint mid, Keypoint end) {
    // Create vectors from mid to start and mid to end
    final dx1 = start.x - mid.x;
    final dy1 = start.y - mid.y;
    final dx2 = end.x - mid.x;
    final dy2 = end.y - mid.y;

    // Dot product
    final dotProduct = dx1 * dx2 + dy1 * dy2;

    // Magnitudes
    final mag1 = sqrt(dx1 * dx1 + dy1 * dy1);
    final mag2 = sqrt(dx2 * dx2 + dy2 * dy2);

    if (mag1 == 0 || mag2 == 0) return 0.0;

    // Cosine of angle
    final cosAngle = dotProduct / (mag1 * mag2);
    // Clamp to [-1, 1] to avoid NaN from acos due to floating-point errors
    final clamped = cosAngle.clamp(-1.0, 1.0);

    // Convert radians to degrees
    final angleRadians = acos(clamped);
    final angleDegrees = angleRadians * 180.0 / pi;

    return angleDegrees;
  }

  /// Validate that three keypoints have sufficient confidence
  static bool areKeypointsValid(
    Keypoint k1,
    Keypoint k2,
    Keypoint k3, {
    double threshold = confidenceThreshold,
  }) {
    return k1.score >= threshold &&
        k2.score >= threshold &&
        k3.score >= threshold;
  }

  /// Compute average confidence from three keypoints
  static double averageConfidence(Keypoint k1, Keypoint k2, Keypoint k3) {
    return (k1.score + k2.score + k3.score) / 3;
  }

  /// Create a JointAngle from three keypoints
  static JointAngle _createJointAngle(
    String name,
    Keypoint start,
    Keypoint mid,
    Keypoint end, {
    double threshold = confidenceThreshold,
  }) {
    final isValid = areKeypointsValid(start, mid, end, threshold: threshold);
    final angle = isValid ? calculateAngle(start, mid, end) : 0.0;
    final conf = averageConfidence(start, mid, end);

    return JointAngle(
      jointName: name,
      angle: angle,
      confidence: conf,
      isValid: isValid,
    );
  }

  /// Calculate all key joint angles from a keypoint list.
  /// Expected keypoint order (from ML Kit):
  /// 0: nose, 9: leftShoulder, 10: rightShoulder, 11: leftElbow, 12: rightElbow,
  /// 13: leftWrist, 14: rightWrist, 21: leftHip, 22: rightHip, 23: leftKnee,
  /// 24: rightKnee, 25: leftAnkle, 26: rightAnkle
  static PoseAngles calculatePoseAngles(List<Keypoint> keypoints) {
    if (keypoints.length < 27) {
      // Not enough keypoints
      return PoseAngles(allAngles: {});
    }

    final angles = <String, JointAngle>{};

    // ===== ELBOWS =====
    // Left elbow: shoulder (9) -> elbow (11) -> wrist (13)
    if (keypoints.length > 13) {
      final leftElbow = _createJointAngle(
        'Left Elbow',
        keypoints[9],
        keypoints[11],
        keypoints[13],
      );
      angles['leftElbow'] = leftElbow;
    }

    // Right elbow: shoulder (10) -> elbow (12) -> wrist (14)
    if (keypoints.length > 14) {
      final rightElbow = _createJointAngle(
        'Right Elbow',
        keypoints[10],
        keypoints[12],
        keypoints[14],
      );
      angles['rightElbow'] = rightElbow;
    }

    // ===== KNEES =====
    // Left knee: hip (21) -> knee (23) -> ankle (25)
    if (keypoints.length > 25) {
      final leftKnee = _createJointAngle(
        'Left Knee',
        keypoints[21],
        keypoints[23],
        keypoints[25],
      );
      angles['leftKnee'] = leftKnee;
    }

    // Right knee: hip (22) -> knee (24) -> ankle (26)
    if (keypoints.length > 26) {
      final rightKnee = _createJointAngle(
        'Right Knee',
        keypoints[22],
        keypoints[24],
        keypoints[26],
      );
      angles['rightKnee'] = rightKnee;
    }

    // ===== HIPS =====
    // Left hip: shoulder (9) -> hip (21) -> knee (23)
    if (keypoints.length > 23) {
      final leftHip = _createJointAngle(
        'Left Hip',
        keypoints[9],
        keypoints[21],
        keypoints[23],
      );
      angles['leftHip'] = leftHip;
    }

    // Right hip: shoulder (10) -> hip (22) -> knee (24)
    if (keypoints.length > 24) {
      final rightHip = _createJointAngle(
        'Right Hip',
        keypoints[10],
        keypoints[22],
        keypoints[24],
      );
      angles['rightHip'] = rightHip;
    }

    // ===== SHOULDERS =====
    // Left shoulder: ear (7) -> shoulder (9) -> hip (21)
    if (keypoints.length > 21) {
      final leftShoulder = _createJointAngle(
        'Left Shoulder',
        keypoints[7],
        keypoints[9],
        keypoints[21],
      );
      angles['leftShoulder'] = leftShoulder;
    }

    // Right shoulder: ear (8) -> shoulder (10) -> hip (22)
    if (keypoints.length > 22) {
      final rightShoulder = _createJointAngle(
        'Right Shoulder',
        keypoints[8],
        keypoints[10],
        keypoints[22],
      );
      angles['rightShoulder'] = rightShoulder;
    }

    // ===== SPINE (for posture/plank alignment) =====
    // Spine: shoulder midpoint -> hip midpoint -> ankle midpoint alignment
    // Simplified: left shoulder -> left hip -> left ankle
    double? spineAngle;
    if (keypoints.length > 25) {
      try {
        spineAngle = calculateAngle(
          keypoints[9], // left shoulder
          keypoints[21], // left hip
          keypoints[25], // left ankle
        );
      } catch (_) {
        spineAngle = null;
      }
    }

    return PoseAngles(
      leftElbowAngle: angles['leftElbow']?.isValid == true
          ? angles['leftElbow']!.angle
          : null,
      rightElbowAngle: angles['rightElbow']?.isValid == true
          ? angles['rightElbow']!.angle
          : null,
      leftKneeAngle: angles['leftKnee']?.isValid == true
          ? angles['leftKnee']!.angle
          : null,
      rightKneeAngle: angles['rightKnee']?.isValid == true
          ? angles['rightKnee']!.angle
          : null,
      leftHipAngle: angles['leftHip']?.isValid == true
          ? angles['leftHip']!.angle
          : null,
      rightHipAngle: angles['rightHip']?.isValid == true
          ? angles['rightHip']!.angle
          : null,
      leftShoulderAngle: angles['leftShoulder']?.isValid == true
          ? angles['leftShoulder']!.angle
          : null,
      rightShoulderAngle: angles['rightShoulder']?.isValid == true
          ? angles['rightShoulder']!.angle
          : null,
      spineAngle: spineAngle,
      allAngles: angles,
    );
  }
}
