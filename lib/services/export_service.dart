import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../models/workout_log.dart';

/// Exports workout history as a CSV file and triggers the native share sheet.
/// Uses only path_provider (already a dep) and the Share intent.
class ExportService {
  ExportService._();

  /// Generates a CSV string from all workout logs.
  static String _generateCsv(List<WorkoutLog> logs) {
    final buffer = StringBuffer();
    // Header row
    buffer.writeln('Date,Exercise,Duration (sec),Duration (min),Calories Burned');
    // Data rows
    for (final log in logs) {
      final date = DateFormat('yyyy-MM-dd HH:mm').format(log.date);
      final mins = (log.durationSeconds / 60.0).toStringAsFixed(1);
      final cal = log.caloriesBurned.toStringAsFixed(1);
      buffer.writeln('$date,${log.exerciseName},${log.durationSeconds},$mins,$cal');
    }
    return buffer.toString();
  }

  /// Writes the CSV to a temp file and returns the file path.
  /// The caller is responsible for triggering the share sheet.
  static Future<String> exportToFile() async {
    final box = Hive.box<WorkoutLog>('workout_logs');
    final logs = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final csv = _generateCsv(logs);

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/fitpulse_workout_history.csv');
    await file.writeAsString(csv);

    return file.path;
  }

  /// Shows a simple share dialog with the CSV content.
  /// Uses a SnackBar with the file path since share_plus isn't added.
  static Future<void> shareWorkoutHistory(BuildContext context) async {
    try {
      final path = await exportToFile();
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Exported to: $path'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'OK',
            onPressed: () {},
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }
}
