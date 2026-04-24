import 'package:hive/hive.dart';

/// Hive model for a BMI measurement entry.
/// Stored in the 'bmi_records' Hive box for BMI history tracking.
class BMIRecord {
  final double bmi;
  final double weightKg;
  final double heightCm;
  final DateTime date;

  BMIRecord({
    required this.bmi,
    required this.weightKg,
    required this.heightCm,
    required this.date,
  });

  /// Returns the BMI category label
  String get category {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Overweight';
    return 'Obese';
  }
}

/// Manually-written Hive TypeAdapter (typeId: 1)
class BMIRecordAdapter extends TypeAdapter<BMIRecord> {
  @override
  final int typeId = 1;

  @override
  BMIRecord read(BinaryReader reader) {
    return BMIRecord(
      bmi: reader.readDouble(),
      weightKg: reader.readDouble(),
      heightCm: reader.readDouble(),
      date: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, BMIRecord obj) {
    writer.writeDouble(obj.bmi);
    writer.writeDouble(obj.weightKg);
    writer.writeDouble(obj.heightCm);
    writer.writeInt(obj.date.millisecondsSinceEpoch);
  }
}
