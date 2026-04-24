import 'package:hive/hive.dart';

/// Hive model for a completed workout session.
/// Stored persistently in the 'workout_logs' Hive box.
class WorkoutLog {
  final String exerciseName;
  final DateTime date;
  final int durationSeconds;
  final double caloriesBurned;

  WorkoutLog({
    required this.exerciseName,
    required this.date,
    required this.durationSeconds,
    required this.caloriesBurned,
  });
}

/// Manually-written Hive TypeAdapter (no build_runner required).
/// typeId must be unique across all registered adapters.
class WorkoutLogAdapter extends TypeAdapter<WorkoutLog> {
  @override
  final int typeId = 0;

  @override
  WorkoutLog read(BinaryReader reader) {
    return WorkoutLog(
      exerciseName: reader.readString(),
      date: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      durationSeconds: reader.readInt(),
      caloriesBurned: reader.readDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, WorkoutLog obj) {
    writer.writeString(obj.exerciseName);
    writer.writeInt(obj.date.millisecondsSinceEpoch);
    writer.writeInt(obj.durationSeconds);
    writer.writeDouble(obj.caloriesBurned);
  }
}
