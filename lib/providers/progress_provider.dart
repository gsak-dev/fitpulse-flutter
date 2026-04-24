import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/workout_log.dart';
import '../services/firestore_service.dart';

/// Manages workout history, streak calculation, and aggregate statistics.
class ProgressProvider with ChangeNotifier {
  List<WorkoutLog> _logs = [];

  List<WorkoutLog> get logs => List.unmodifiable(_logs);

  /// Total calories burned across all sessions
  double get totalCalories =>
      _logs.fold(0.0, (sum, l) => sum + l.caloriesBurned);

  /// Total workout time in seconds
  int get totalSeconds =>
      _logs.fold(0, (sum, l) => sum + l.durationSeconds);

  ProgressProvider() {
    _loadLogs();
  }

  void _loadLogs() {
    final box = Hive.box<WorkoutLog>('workout_logs');
    _logs = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // newest first
    notifyListeners();
  }

  /// Persists a completed workout log and updates the provider state.
  Future<void> addLog(WorkoutLog log) async {
    final box = Hive.box<WorkoutLog>('workout_logs');
    await box.add(log);
    _logs.insert(0, log);
    notifyListeners();

    try {
      await FirestoreService().saveWorkoutLog(log);
    } catch (e) {
      debugPrint('Failed to save workout log to cloud: $e');
    }
  }

  /// Syncs logs from the cloud down to local storage.
  Future<void> syncFromCloud() async {
    try {
      final cloudLogs = await FirestoreService().getWorkoutLogs();
      if (cloudLogs.isNotEmpty) {
        final box = Hive.box<WorkoutLog>('workout_logs');
        await box.clear();
        await box.addAll(cloudLogs);
        _logs = cloudLogs;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to sync workout logs from cloud: $e');
    }
  }

  // ─── Streak Algorithm ────────────────────────────────────────────────────
  //
  // 1. Collect unique calendar dates from all logs (normalised to midnight).
  // 2. Sort descending (most-recent first).
  // 3. If the most-recent workout was more than 1 day ago, streak = 0.
  // 4. Walk through consecutive dates; increment streak while the gap == 1 day.
  //    Break as soon as the gap > 1 day (streak is broken).
  //
  int get streak {
    if (_logs.isEmpty) return 0;

    // Unique calendar days
    final uniqueDays = _logs
        .map((l) => DateTime(l.date.year, l.date.month, l.date.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a)); // newest first

    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);

    // If most-recent workout was more than 1 day ago, streak is broken
    final daysSinceLast = todayNorm.difference(uniqueDays.first).inDays;
    if (daysSinceLast > 1) return 0;

    int count = 1;
    for (int i = 0; i < uniqueDays.length - 1; i++) {
      final gap = uniqueDays[i].difference(uniqueDays[i + 1]).inDays;
      if (gap == 1) {
        count++;
      } else {
        break; // gap > 1 means streak ended here
      }
    }
    return count;
  }

  // ─── Weekly chart data ───────────────────────────────────────────────────

  /// Returns calories burned for each of the past 7 days (index 0 = 6 days ago).
  List<double> get weeklyCalories {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = DateTime(now.year, now.month, now.day - (6 - i));
      return _logs
          .where((l) => _sameDay(l.date, day))
          .fold(0.0, (sum, l) => sum + l.caloriesBurned);
    });
  }

  /// Returns workout minutes for each of the past 7 days.
  List<double> get weeklyMinutes {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = DateTime(now.year, now.month, now.day - (6 - i));
      return _logs
          .where((l) => _sameDay(l.date, day))
          .fold(0.0, (sum, l) => sum + l.durationSeconds / 60.0);
    });
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
