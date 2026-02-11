import 'dart:typed_data';

import '../../domain/entities/posture_entity.dart';
import '../../domain/repositories/posture_repository.dart';
import '../../ml/pose_detection_service.dart';
import '../../models/pose.dart';
import '../../utils/posture_classifier.dart';

class PostureRepositoryImpl implements PostureRepository {
  final PoseDetectionService poseDetectionService;

  PostureRepositoryImpl({required this.poseDetectionService});

  @override
  Future<PostureEntity> analyzePosture(List<int> imageBytes) async {
    final pose = await poseDetectionService.estimatePoseFromBytes(
      Uint8List.fromList(imageBytes),
    );

    final keypoints = _mapPoseToKeypoints(pose);

    if (keypoints.isEmpty) {
      throw Exception('Pose detection did not return any keypoints.');
    }

    return PostureEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      classification: PostureClassifier.classify(keypoints),
      confidence: PostureClassifier.averageConfidence(keypoints),
      timestamp: DateTime.now(),
      keypoints: keypoints,
    );
  }

  @override
  Future<List<PostureEntity>> getPostureHistory() async {
    // Placeholder - implement with local storage or database
    return [];
  }

  @override
  Future<void> savePostureAnalysis(PostureEntity posture) async {
    // Placeholder - implement with local storage or database
  }

  List<KeypointEntity> _mapPoseToKeypoints(Pose pose) {
    return pose.keypoints.asMap().entries.map((entry) {
      final index = entry.key;
      final kp = entry.value;
      return KeypointEntity(
        index: index,
        x: kp.x,
        y: kp.y,
        confidence: kp.score,
      );
    }).toList();
  }
}
