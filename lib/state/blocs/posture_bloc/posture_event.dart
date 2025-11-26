part of 'posture_bloc.dart';

abstract class PostureEvent extends Equatable {
  const PostureEvent();

  @override
  List<Object?> get props => [];
}

class AnalyzePostureEvent extends PostureEvent {
  final List<int> imageBytes;

  const AnalyzePostureEvent(this.imageBytes);

  @override
  List<Object?> get props => [imageBytes];
}

class LoadPostureHistoryEvent extends PostureEvent {
  const LoadPostureHistoryEvent();
}
