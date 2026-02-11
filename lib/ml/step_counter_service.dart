import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for handling step counter data from device sensors
class StepCounterService {
  static final StepCounterService _instance = StepCounterService._internal();

  factory StepCounterService() {
    return _instance;
  }

  StepCounterService._internal();

  late StreamSubscription<StepCount> _stepCountStream;
  int _currentSteps = 0;
  int _dailySteps = 0;
  bool _isInitialized = false;
  DateTime _lastResetDate = DateTime.now();

  // Stream controllers
  final _stepCountController = StreamController<int>.broadcast();
  final _dailyStepsController = StreamController<int>.broadcast();

  Stream<int> get stepCountStream => _stepCountController.stream;
  Stream<int> get dailyStepsStream => _dailyStepsController.stream;

  int get currentSteps => _currentSteps;
  int get dailySteps => _dailySteps;

  /// Initialize the step counter service
  Future<void> initialize() async {
    if (_isInitialized) return;

    await _requestPermissions();
    await _loadDailyStepsFromStorage();
    _setupStepCountListener();
    _isInitialized = true;
  }

  /// Request required permissions
  Future<void> _requestPermissions() async {
    final status = await Permission.activityRecognition.request();
    if (!status.isGranted) {
      throw Exception('Activity recognition permission not granted');
    }
  }

  /// Setup step count listener from pedometer
  void _setupStepCountListener() {
    _stepCountStream = Pedometer.stepCountStream.listen(
      (StepCount event) {
        _currentSteps = event.steps;
        _updateDailySteps();
        _stepCountController.add(_currentSteps);
      },
      onError: (error) {
        debugPrint('Pedometer error: $error');
      },
    );
  }

  /// Update daily steps and check for day reset
  void _updateDailySteps() {
    final now = DateTime.now();

    // Check if we need to reset daily steps (new day)
    if (!_isSameDay(_lastResetDate, now)) {
      _dailySteps = _currentSteps;
      _lastResetDate = now;
      _saveDailyStepsToStorage(_dailySteps);
    } else {
      // Calculate daily steps from base steps
      if (_dailySteps == 0) {
        _dailySteps = _currentSteps;
      } else {
        _dailySteps = _currentSteps;
      }
    }

    _dailyStepsController.add(_dailySteps);
  }

  /// Save daily steps to storage
  Future<void> _saveDailyStepsToStorage(int steps) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final dateKey = 'daily_steps_${today.year}_${today.month}_${today.day}';
    await prefs.setInt(dateKey, steps);
  }

  /// Load daily steps from storage
  Future<void> _loadDailyStepsFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final dateKey = 'daily_steps_${today.year}_${today.month}_${today.day}';
    _dailySteps = prefs.getInt(dateKey) ?? 0;
    _lastResetDate = today;
  }

  /// Get steps for a specific date
  Future<int> getStepsForDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey = 'daily_steps_${date.year}_${date.month}_${date.day}';
    return prefs.getInt(dateKey) ?? 0;
  }

  /// Get weekly steps data
  Future<Map<String, int>> getWeeklySteps() async {
    final prefs = await SharedPreferences.getInstance();
    final weeklyData = <String, int>{};
    final now = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = 'daily_steps_${date.year}_${date.month}_${date.day}';
      final steps = prefs.getInt(dateKey) ?? 0;
      final dayName = _getDayName(date.weekday);
      weeklyData[dayName] = steps;
    }

    return weeklyData;
  }

  /// Get monthly steps data
  Future<Map<String, int>> getMonthlySteps() async {
    final prefs = await SharedPreferences.getInstance();
    final monthlyData = <String, int>{};
    final now = DateTime.now();
    final daysInMonth = _getDaysInMonth(now.year, now.month);

    for (int i = 0; i < daysInMonth; i++) {
      final date = DateTime(now.year, now.month, i + 1);
      final dateKey = 'daily_steps_${date.year}_${date.month}_${date.day}';
      final steps = prefs.getInt(dateKey) ?? 0;
      monthlyData['Day ${i + 1}'] = steps;
    }

    return monthlyData;
  }

  /// Reset daily steps
  Future<void> resetDailySteps() async {
    _dailySteps = 0;
    _currentSteps = 0;
    _lastResetDate = DateTime.now();
    await _saveDailyStepsToStorage(0);
    _dailyStepsController.add(_dailySteps);
  }

  /// Check if two dates are the same day
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// Get day name from weekday number
  String _getDayName(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[weekday - 1];
  }

  /// Get days in month
  int _getDaysInMonth(int year, int month) {
    if (month == 2) {
      return (year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)) ? 29 : 28;
    }
    return [31, 31, 30, 31, 30, 31, 31, 31, 30, 31, 30, 31][month - 1];
  }

  /// Dispose resources
  void dispose() {
    _stepCountStream.cancel();
    _stepCountController.close();
    _dailyStepsController.close();
  }
}
