enum ExerciseType { squat, pushup, jumpingJack, plank, unknown }

extension ExerciseTypeExtension on ExerciseType {
  String get displayName {
    switch (this) {
      case ExerciseType.squat:
        return 'Squat';
      case ExerciseType.pushup:
        return 'Push-up';
      case ExerciseType.jumpingJack:
        return 'Jumping Jack';
      case ExerciseType.plank:
        return 'Plank';
      case ExerciseType.unknown:
        return 'Unknown Exercise';
    }
  }

  String get icon {
    switch (this) {
      case ExerciseType.squat:
        return '🏋️';
      case ExerciseType.pushup:
        return '💪';
      case ExerciseType.jumpingJack:
        return '🤸';
      case ExerciseType.plank:
        return '📍';
      case ExerciseType.unknown:
        return '❓';
    }
  }
}

/// Represents the current state of an exercise session
class ExerciseState {
  final ExerciseType exerciseType;
  final int repCount;
  final bool isInProgress;
  final double? currentPhaseProgress; // 0-1 for current movement phase
  final DateTime lastDetectedTime;

  const ExerciseState({
    required this.exerciseType,
    required this.repCount,
    required this.isInProgress,
    this.currentPhaseProgress,
    required this.lastDetectedTime,
  });

  ExerciseState copyWith({
    ExerciseType? exerciseType,
    int? repCount,
    bool? isInProgress,
    double? currentPhaseProgress,
    DateTime? lastDetectedTime,
  }) {
    return ExerciseState(
      exerciseType: exerciseType ?? this.exerciseType,
      repCount: repCount ?? this.repCount,
      isInProgress: isInProgress ?? this.isInProgress,
      currentPhaseProgress: currentPhaseProgress ?? this.currentPhaseProgress,
      lastDetectedTime: lastDetectedTime ?? this.lastDetectedTime,
    );
  }

  @override
  String toString() =>
      'ExerciseState($exerciseType: $repCount reps, inProgress: $isInProgress)';
}
