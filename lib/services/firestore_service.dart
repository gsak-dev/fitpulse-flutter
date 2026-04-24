import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/workout_log.dart';
import '../models/bmi_record.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Helper to get current user ID
  String? get uid => _auth.currentUser?.uid;

  // ---------------------------------------------------------------------------
  // User Profile Data
  // ---------------------------------------------------------------------------

  Future<void> saveUserProfile(double weight, double height) async {
    if (uid == null) return;
    await _db.collection('users').doc(uid).set({
      'weight': weight,
      'height': height,
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    if (uid == null) return null;
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }

  // ---------------------------------------------------------------------------
  // Workout Logs
  // ---------------------------------------------------------------------------

  Future<void> saveWorkoutLog(WorkoutLog log) async {
    if (uid == null) return;
    final docId = log.date.millisecondsSinceEpoch.toString();
    await _db
        .collection('users')
        .doc(uid)
        .collection('workouts')
        .doc(docId)
        .set({
      'exerciseName': log.exerciseName,
      'durationSeconds': log.durationSeconds,
      'caloriesBurned': log.caloriesBurned,
      'date': log.date.toIso8601String(),
    });
  }

  Future<List<WorkoutLog>> getWorkoutLogs() async {
    if (uid == null) return [];
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('workouts')
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return WorkoutLog(
        exerciseName: data['exerciseName'],
        durationSeconds: data['durationSeconds'] ?? 0,
        caloriesBurned: (data['caloriesBurned'] as num).toDouble(),
        date: DateTime.parse(data['date']),
      );
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // BMI Records
  // ---------------------------------------------------------------------------

  Future<void> saveBmiRecord(BMIRecord record) async {
    if (uid == null) return;
    final docId = record.date.millisecondsSinceEpoch.toString();
    await _db
        .collection('users')
        .doc(uid)
        .collection('bmi_records')
        .doc(docId)
        .set({
      'bmi': record.bmi,
      'weightKg': record.weightKg,
      'heightCm': record.heightCm,
      'date': record.date.toIso8601String(),
    });
  }

  Future<List<BMIRecord>> getBmiRecords() async {
    if (uid == null) return [];
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('bmi_records')
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return BMIRecord(
        bmi: (data['bmi'] as num).toDouble(),
        weightKg: (data['weightKg'] as num).toDouble(),
        heightCm: (data['heightCm'] as num).toDouble(),
        date: DateTime.parse(data['date']),
      );
    }).toList();
  }
}
