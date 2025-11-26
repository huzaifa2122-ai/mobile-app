import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/posture_entity.dart';
import '../../../domain/repositories/posture_repository.dart';

part 'posture_event.dart';
part 'posture_state.dart';

class PostureBloc extends Bloc<PostureEvent, PostureState> {
  final PostureRepository repository;

  PostureBloc({required this.repository}) : super(PostureInitial()) {
    on<AnalyzePostureEvent>(_onAnalyzePosture);
    on<LoadPostureHistoryEvent>(_onLoadPostureHistory);
  }

  Future<void> _onAnalyzePosture(
    AnalyzePostureEvent event,
    Emitter<PostureState> emit,
  ) async {
    emit(PostureLoading());
    try {
      final posture = await repository.analyzePosture(event.imageBytes);
      emit(PostureLoaded(posture));
    } catch (e) {
      emit(PostureError(e.toString()));
    }
  }

  Future<void> _onLoadPostureHistory(
    LoadPostureHistoryEvent event,
    Emitter<PostureState> emit,
  ) async {
    emit(PostureLoading());
    try {
      final history = await repository.getPostureHistory();
      emit(PostureHistoryLoaded(history));
    } catch (e) {
      emit(PostureError(e.toString()));
    }
  }
}
