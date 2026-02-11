enum PoseDetectionState { detected, partial, notDetected }

class PoseValidationResult {
  final PoseDetectionState state;
  final double averageConfidence;
  final int detectedLandmarks;
  final List<int> missingLandmarkIndices;

  const PoseValidationResult({
    required this.state,
    required this.averageConfidence,
    required this.detectedLandmarks,
    required this.missingLandmarkIndices,
  });
}
