import 'dart:typed_data';

import '../../domain/entities/posture_entity.dart';
import '../../domain/repositories/posture_repository.dart';
import '../../ml/movenet_service.dart';
import '../../utils/posture_classifier.dart';

class PostureRepositoryImpl implements PostureRepository {
  final MoveNetService moveNetService;

  PostureRepositoryImpl({required this.moveNetService});

  @override
  Future<PostureEntity> analyzePosture(List<int> imageBytes) async {
    final keypoints = await moveNetService.estimatePoseFromBytes(
      Uint8List.fromList(imageBytes),
    );

    if (keypoints.isEmpty) {
      throw Exception('MoveNet did not return any keypoints.');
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

}
