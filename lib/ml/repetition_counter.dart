/// Tracks the state of a repetition counting session for a single exercise.
/// Uses angle thresholds and state transitions to count complete reps.
class RepetitionCounter {
  final double downThreshold; // e.g., for squat: knee < 90°
  final double upThreshold; // e.g., for squat: knee > 130°
  final int minFramesForConfirmation; // minimum frames to confirm state change

  // Internal state tracking
  bool _isDown = false; // true if in "down" position
  int _frameCounter = 0; // count frames in current state
  int _repCount = 0;
  final List<double> _angleHistory = []; // Recent angle values

  RepetitionCounter({
    required this.downThreshold,
    required this.upThreshold,
    this.minFramesForConfirmation = 3,
  }) {
    assert(downThreshold < upThreshold, 'downThreshold must be < upThreshold');
  }

  /// Process a new angle value and return updated rep count.
  /// Call this every frame with the current joint angle.
  int processAngle(double angle) {
    _angleHistory.add(angle);
    if (_angleHistory.length > 60) {
      _angleHistory.removeAt(0); // Keep last 60 frames (~2s at 30fps)
    }

    // Simple state machine:
    // If below downThreshold, we're in "down" position
    // If above upThreshold, we're in "up" position
    // Transition from down->up after minFramesForConfirmation frames
    // Each up->down transition = 1 rep

    if (_isDown) {
      // Currently in down position, check if we've moved up
      if (angle > upThreshold) {
        _frameCounter++;
        if (_frameCounter >= minFramesForConfirmation) {
          // Confirm transition to up
          _isDown = false;
          _frameCounter = 0;
          _repCount++; // Complete rep!
        }
      } else {
        // Still in down, reset frame counter
        _frameCounter = 0;
      }
    } else {
      // Currently in up position, check if we've moved down
      if (angle < downThreshold) {
        _frameCounter++;
        if (_frameCounter >= minFramesForConfirmation) {
          // Confirm transition to down
          _isDown = true;
          _frameCounter = 0;
        }
      } else {
        // Still in up, reset frame counter
        _frameCounter = 0;
      }
    }

    return _repCount;
  }

  /// Get current rep count
  int getRepCount() => _repCount;

  /// Check if user is currently in the "down" position
  bool isInDownPosition() => _isDown;

  /// Get progress towards completing a rep (0-1)
  double getPhaseProgress(double currentAngle) {
    if (_isDown) {
      // Progress from downThreshold to upThreshold
      final progress =
          (currentAngle - downThreshold) / (upThreshold - downThreshold);
      return progress.clamp(0.0, 1.0);
    } else {
      // Progress from upThreshold to downThreshold (reverse)
      final progress =
          (upThreshold - currentAngle) / (upThreshold - downThreshold);
      return progress.clamp(0.0, 1.0);
    }
  }

  /// Get average angle from recent history
  double getAverageAngle() {
    if (_angleHistory.isEmpty) return 0;
    final sum = _angleHistory.reduce((a, b) => a + b);
    return sum / _angleHistory.length;
  }

  /// Reset the counter (e.g., when switching exercises)
  void reset() {
    _isDown = false;
    _frameCounter = 0;
    _repCount = 0;
    _angleHistory.clear();
  }

  @override
  String toString() => 'RepCounter($_repCount reps, down=$_isDown)';
}
