import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/exercise.dart';

/// Controls the countdown timer, rest intervals, and active workout state.
///
/// Timer lifecycle:
///   1. User presses Start → exercise timer counts down
///   2. Exercise timer hits 0 → rest phase begins automatically
///   3. Rest timer hits 0 → workout is marked complete
///   User can skip rest at any time via [skipRest].
class WorkoutProvider with ChangeNotifier {
  Exercise? _exercise;
  int _totalSeconds = 30;
  int _remainingSeconds = 30;
  bool _isRunning = false;
  bool _isCompleted = false;
  Timer? _timer;

  // ─── Rest interval state ────────────────────────────────────────────────
  int _restSeconds = 15;       // configurable rest duration
  int _restRemaining = 0;
  bool _isResting = false;

  Exercise? get exercise => _exercise;
  int get totalSeconds => _totalSeconds;
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  bool get isCompleted => _isCompleted;

  int get restSeconds => _restSeconds;
  int get restRemaining => _restRemaining;
  bool get isResting => _isResting;

  /// Progress ratio (1.0 → full, 0.0 → done)
  double get progress =>
      _totalSeconds == 0 ? 0 : _remainingSeconds / _totalSeconds;

  /// Rest progress ratio
  double get restProgress =>
      _restSeconds == 0 ? 0 : _restRemaining / _restSeconds;

  // ─── Setup ──────────────────────────────────────────────────────────────

  void setExercise(Exercise exercise) {
    _exercise = exercise;
    _totalSeconds = exercise.durationOptions.first;
    _remainingSeconds = _totalSeconds;
    _isRunning = false;
    _isCompleted = false;
    _isResting = false;
    _restRemaining = 0;
    _timer?.cancel();
    notifyListeners();
  }

  void setDuration(int seconds) {
    _totalSeconds = seconds;
    _remainingSeconds = seconds;
    _isRunning = false;
    _isCompleted = false;
    _isResting = false;
    _restRemaining = 0;
    _timer?.cancel();
    notifyListeners();
  }

  /// Set the rest interval duration (0 = no rest)
  void setRestDuration(int seconds) {
    _restSeconds = seconds;
    notifyListeners();
  }

  // ─── Timer controls ─────────────────────────────────────────────────────

  void start() {
    if (_isRunning || _isCompleted || _isResting) return;
    _isRunning = true;
    notifyListeners();

    // Tick every second, decrement remaining time
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        // Exercise timer finished → start rest phase
        _timer?.cancel();
        _isRunning = false;

        if (_restSeconds > 0) {
          _startRestPhase();
        } else {
          // No rest configured → mark complete immediately
          _isCompleted = true;
          notifyListeners();
        }
      }
    });
  }

  void _startRestPhase() {
    _isResting = true;
    _restRemaining = _restSeconds;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_restRemaining > 0) {
        _restRemaining--;
        notifyListeners();
      } else {
        // Rest finished → mark workout complete
        _timer?.cancel();
        _isResting = false;
        _isCompleted = true;
        notifyListeners();
      }
    });
  }

  /// Skip the rest phase and complete immediately
  void skipRest() {
    if (!_isResting) return;
    _timer?.cancel();
    _isResting = false;
    _restRemaining = 0;
    _isCompleted = true;
    notifyListeners();
  }

  void pause() {
    if (!_isRunning) return;
    _isRunning = false;
    _timer?.cancel();
    notifyListeners();
  }

  void reset() {
    _timer?.cancel();
    _isRunning = false;
    _isCompleted = false;
    _isResting = false;
    _restRemaining = 0;
    _remainingSeconds = _totalSeconds;
    notifyListeners();
  }

  /// Calculate calories burned using the MET formula:
  /// Calories = MET × weight(kg) × duration(hours)
  double calculateCalories(double weightKg) {
    if (_exercise == null) return 0;
    final durationHours = _totalSeconds / 3600.0;
    return _exercise!.metValue * weightKg * durationHours;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
