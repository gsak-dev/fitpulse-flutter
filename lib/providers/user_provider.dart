import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../services/firestore_service.dart';

/// Manages the user's physical profile (weight, height) persisted in Hive.
class UserProvider with ChangeNotifier {
  double _weightKg = 70.0;
  double _heightCm = 170.0;
  bool _isProfileSet = false;

  double get weightKg => _weightKg;
  double get heightCm => _heightCm;
  bool get isProfileSet => _isProfileSet;

  UserProvider() {
    _loadProfile();
  }

  void _loadProfile() {
    final box = Hive.box('user_settings');
    if (box.containsKey('weight') && box.containsKey('height')) {
      _weightKg = box.get('weight', defaultValue: 70.0);
      _heightCm = box.get('height', defaultValue: 170.0);
      _isProfileSet = true;
      notifyListeners();
    }
  }

  Future<void> saveProfile(double weightKg, double heightCm) async {
    _weightKg = weightKg;
    _heightCm = heightCm;
    _isProfileSet = true;
    final box = Hive.box('user_settings');
    await box.put('weight', weightKg);
    await box.put('height', heightCm);
    notifyListeners();

    try {
      await FirestoreService().saveUserProfile(weightKg, heightCm);
    } catch (e) {
      debugPrint('Failed to save user profile to cloud: $e');
    }
  }

  Future<void> syncFromCloud() async {
    try {
      final data = await FirestoreService().getUserProfile();
      if (data != null) {
        _weightKg = (data['weight'] as num).toDouble();
        _heightCm = (data['height'] as num).toDouble();
        _isProfileSet = true;

        final box = Hive.box('user_settings');
        await box.put('weight', _weightKg);
        await box.put('height', _heightCm);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to sync user profile from cloud: $e');
    }
  }
}
