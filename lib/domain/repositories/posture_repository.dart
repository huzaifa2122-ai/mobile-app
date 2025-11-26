import '../entities/posture_entity.dart';

abstract class PostureRepository {
  Future<PostureEntity> analyzePosture(List<int> imageBytes);
  Future<List<PostureEntity>> getPostureHistory();
  Future<void> savePostureAnalysis(PostureEntity posture);
}
