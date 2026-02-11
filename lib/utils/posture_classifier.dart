import '../domain/entities/posture_entity.dart';

class PostureClassifier {
  const PostureClassifier._();

  static const double _minDetectionConfidence = 0.3;

  static double averageConfidence(List<KeypointEntity> keypoints) {
    if (keypoints.isEmpty) {
      return 0;
    }
    final total = keypoints.fold<double>(0, (sum, kp) => sum + kp.confidence);
    return total / keypoints.length;
  }

  static String classify(List<KeypointEntity> keypoints) {
    if (averageConfidence(keypoints) < _minDetectionConfidence) {
      return 'no_person';
    }

    final leftShoulder = _keypointByIndex(keypoints, 5);
    final rightShoulder = _keypointByIndex(keypoints, 6);
    final leftHip = _keypointByIndex(keypoints, 11);
    final rightHip = _keypointByIndex(keypoints, 12);
    final nose = _keypointByIndex(keypoints, 0);

    if (leftShoulder == null ||
        rightShoulder == null ||
        leftHip == null ||
        rightHip == null ||
        nose == null) {
      return 'unknown';
    }

    final shoulderAvgY = (leftShoulder.y + rightShoulder.y) / 2;
    final hipAvgY = (leftHip.y + rightHip.y) / 2;
    final headToShoulder = shoulderAvgY - nose.y;

    final verticalDifference = hipAvgY - shoulderAvgY;

    if (verticalDifference > 0.18 && headToShoulder > 0.08) {
      return 'good';
    }

    if (verticalDifference > 0.12) {
      return 'forward_head';
    }

    return 'slouching';
  }

  static KeypointEntity? _keypointByIndex(List<KeypointEntity> keypoints, int index) {
    for (final keypoint in keypoints) {
      if (keypoint.index == index) {
        return keypoint;
      }
    }
    return null;
  }
}



