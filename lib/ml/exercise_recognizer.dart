import '../models/joint_angle.dart';
import '../models/exercise.dart';
import 'repetition_counter.dart';

/// Recognizes exercise types and maintains repetition counts.
/// Uses angle patterns and heuristics to detect what exercise is being performed.
class ExerciseRecognizer {
  final Map<ExerciseType, RepetitionCounter> _counters = {};

  /// Thresholds for exercise detection and rep counting
  static const Map<ExerciseType, Map<String, double>> thresholds = {
    ExerciseType.squat: {
      'kneeDown': 90,
      'kneeUp': 130,
      'hipMinAngle': 70, // ensure hip is flexed enough for squat
    },
    ExerciseType.pushup: {
      'elbowDown': 45, // pushed all the way in
      'elbowUp': 120, // arms fully extended
    },
    ExerciseType.jumpingJack: {
      'shoulderDown': 40, // arms down at sides
      'shoulderUp': 150, // arms raised overhead
    },
    ExerciseType.plank: {
      'spineMinAngle': 160, // nearly straight spine
      'shoulderMinAngle': 80, // shoulders not collapsed
    },
  };

  ExerciseRecognizer() {
    _initializeCounters();
  }

  void _initializeCounters() {
    _counters[ExerciseType.squat] = RepetitionCounter(
      downThreshold: thresholds[ExerciseType.squat]!['kneeDown']!,
      upThreshold: thresholds[ExerciseType.squat]!['kneeUp']!,
    );
    _counters[ExerciseType.pushup] = RepetitionCounter(
      downThreshold: thresholds[ExerciseType.pushup]!['elbowDown']!,
      upThreshold: thresholds[ExerciseType.pushup]!['elbowUp']!,
    );
    _counters[ExerciseType.jumpingJack] = RepetitionCounter(
      downThreshold: thresholds[ExerciseType.jumpingJack]!['shoulderDown']!,
      upThreshold: thresholds[ExerciseType.jumpingJack]!['shoulderUp']!,
    );
    // Plank is not a repetition-based exercise, so no counter needed
  }

  /// Analyze pose angles and detect which exercise is being performed.
  /// Returns the detected exercise type.
  ExerciseType detectExercise(PoseAngles angles) {
    // Score each exercise based on available angles
    final scores = <ExerciseType, double>{};

    // SQUAT detection: strong knee and hip angles
    if (angles.leftKneeAngle != null || angles.rightKneeAngle != null) {
      final kneeAngle = angles.leftKneeAngle ?? angles.rightKneeAngle ?? 0;
      final hipAngle = angles.leftHipAngle ?? angles.rightHipAngle ?? 0;

      double score = 0;
      // Strong knee motion and moderate hip bend = squat
      if (kneeAngle < 120 && hipAngle < 120) score += 2;
      if (kneeAngle < 100) score += 1; // Lower knee = more squat-like
      if (hipAngle > 60 && hipAngle < 130) score += 1;

      scores[ExerciseType.squat] = score;
    }

    // PUSHUP detection: strong elbow angles
    if (angles.leftElbowAngle != null || angles.rightElbowAngle != null) {
      final elbowAngle = angles.leftElbowAngle ?? angles.rightElbowAngle ?? 0;

      double score = 0;
      if (elbowAngle > 30 && elbowAngle < 160) score += 2;
      if (elbowAngle < 60) score += 1; // Elbows very bent
      if (elbowAngle > 140) score += 1; // Arms almost fully extended

      scores[ExerciseType.pushup] = score;
    }

    // JUMPING JACK detection: large shoulder angle changes
    if (angles.leftShoulderAngle != null || angles.rightShoulderAngle != null) {
      final shoulderAngle =
          angles.leftShoulderAngle ?? angles.rightShoulderAngle ?? 0;

      double score = 0;
      if (shoulderAngle > 50 && shoulderAngle < 160) score += 1;
      if (shoulderAngle > 140) score += 2; // Arms high = jumping jack phase
      if (shoulderAngle < 60) score += 1; // Arms down

      scores[ExerciseType.jumpingJack] = score;
    }

    // PLANK detection: upright spine with stable pose
    if (angles.spineAngle != null) {
      final spineAngle = angles.spineAngle!;

      double score = 0;
      if (spineAngle > 150) score += 2; // Nearly straight
      if (angles.leftShoulderAngle != null &&
          angles.leftShoulderAngle! > 60 &&
          angles.leftShoulderAngle! < 110) {
        score += 1;
      }

      scores[ExerciseType.plank] = score;
    }

    // Find the exercise with the highest score
    if (scores.isEmpty) return ExerciseType.unknown;

    double maxScore = 0;
    ExerciseType detected = ExerciseType.unknown;
    scores.forEach((exercise, score) {
      if (score > maxScore) {
        maxScore = score;
        detected = exercise;
      }
    });

    // Only return a detected exercise if score is significant
    return maxScore >= 2 ? detected : ExerciseType.unknown;
  }

  /// Process angles and update repetition counters.
  /// Call this every frame with the latest pose angles.
  /// Returns the updated ExerciseState.
  ExerciseState processFrame(PoseAngles angles, ExerciseType exerciseType) {
    // Get the appropriate counter
    final counter = _counters[exerciseType];
    if (counter == null) {
      // No counter for this exercise type (e.g., plank)
      return ExerciseState(
        exerciseType: exerciseType,
        repCount: 0,
        isInProgress: false,
        currentPhaseProgress: null,
        lastDetectedTime: DateTime.now(),
      );
    }

    // Select the appropriate angle based on exercise type
    double? relevantAngle;
    switch (exerciseType) {
      case ExerciseType.squat:
        relevantAngle = angles.leftKneeAngle ?? angles.rightKneeAngle;
        break;
      case ExerciseType.pushup:
        relevantAngle = angles.leftElbowAngle ?? angles.rightElbowAngle;
        break;
      case ExerciseType.jumpingJack:
        relevantAngle = angles.leftShoulderAngle ?? angles.rightShoulderAngle;
        break;
      case ExerciseType.plank:
        relevantAngle = angles.spineAngle;
        break;
      case ExerciseType.unknown:
        relevantAngle = null;
        break;
    }

    if (relevantAngle == null) {
      return ExerciseState(
        exerciseType: exerciseType,
        repCount: counter.getRepCount(),
        isInProgress: false,
        currentPhaseProgress: null,
        lastDetectedTime: DateTime.now(),
      );
    }

    // Process the angle and get updated rep count
    counter.processAngle(relevantAngle);
    final repCount = counter.getRepCount();
    final phaseProgress = counter.getPhaseProgress(relevantAngle);

    return ExerciseState(
      exerciseType: exerciseType,
      repCount: repCount,
      isInProgress: true,
      currentPhaseProgress: phaseProgress,
      lastDetectedTime: DateTime.now(),
    );
  }

  /// Reset all counters (when starting a new session)
  void resetAll() {
    for (final counter in _counters.values) {
      counter.reset();
    }
  }

  /// Reset counter for a specific exercise
  void resetExercise(ExerciseType exercise) {
    _counters[exercise]?.reset();
  }

  /// Get current rep count for an exercise
  int getRepCount(ExerciseType exercise) {
    return _counters[exercise]?.getRepCount() ?? 0;
  }
}
