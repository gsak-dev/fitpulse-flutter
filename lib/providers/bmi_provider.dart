import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/bmi_record.dart';
import '../services/firestore_service.dart';

/// Manages BMI calculation and history stored locally via Hive.
class BMIProvider with ChangeNotifier {
  List<BMIRecord> _records = [];

  List<BMIRecord> get records => List.unmodifiable(_records);
  BMIRecord? get latest => _records.isNotEmpty ? _records.first : null;

  BMIProvider() {
    _loadRecords();
  }

  void _loadRecords() {
    final box = Hive.box<BMIRecord>('bmi_records');
    _records = box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  /// Calculates BMI and saves to Hive.
  /// BMI = weight(kg) / (height(m))^2
  Future<double> calculateAndSave(double weightKg, double heightCm) async {
    final heightM = heightCm / 100.0;
    final bmi = weightKg / (heightM * heightM);

    final record = BMIRecord(
      bmi: double.parse(bmi.toStringAsFixed(1)),
      weightKg: weightKg,
      heightCm: heightCm,
      date: DateTime.now(),
    );

    final box = Hive.box<BMIRecord>('bmi_records');
    await box.add(record);
    _records.insert(0, record);
    notifyListeners();

    try {
      await FirestoreService().saveBmiRecord(record);
    } catch (e) {
      debugPrint('Failed to save BMI to cloud: $e');
    }

    return bmi;
  }

  /// Syncs BMI records from the cloud.
  Future<void> syncFromCloud() async {
    try {
      final cloudRecords = await FirestoreService().getBmiRecords();
      if (cloudRecords.isNotEmpty) {
        final box = Hive.box<BMIRecord>('bmi_records');
        await box.clear();
        await box.addAll(cloudRecords);
        _records = cloudRecords;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to sync BMI records from cloud: $e');
    }
  }
}
