import 'package:equatable/equatable.dart';

class PostureEntity extends Equatable {
  final String id;
  final String classification;
  final double confidence;
  final DateTime timestamp;
  final List<KeypointEntity> keypoints;

  const PostureEntity({
    required this.id,
    required this.classification,
    required this.confidence,
    required this.timestamp,
    required this.keypoints,
  });

  @override
  List<Object?> get props => [id, classification, confidence, timestamp, keypoints];
}

class KeypointEntity extends Equatable {
  final int index;
  final double x;
  final double y;
  final double confidence;

  const KeypointEntity({
    required this.index,
    required this.x,
    required this.y,
    required this.confidence,
  });

  @override
  List<Object?> get props => [index, x, y, confidence];
}
