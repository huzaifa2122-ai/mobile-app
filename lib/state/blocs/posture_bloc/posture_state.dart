part of 'posture_bloc.dart';

abstract class PostureState extends Equatable {
  const PostureState();

  @override
  List<Object?> get props => [];
}

class PostureInitial extends PostureState {}

class PostureLoading extends PostureState {}

class PostureLoaded extends PostureState {
  final PostureEntity posture;

  const PostureLoaded(this.posture);

  @override
  List<Object?> get props => [posture];
}

class PostureHistoryLoaded extends PostureState {
  final List<PostureEntity> history;

  const PostureHistoryLoaded(this.history);

  @override
  List<Object?> get props => [history];
}

class PostureError extends PostureState {
  final String message;

  const PostureError(this.message);

  @override
  List<Object?> get props => [message];
}
