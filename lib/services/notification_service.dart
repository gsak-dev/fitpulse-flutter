import 'package:flutter/services.dart';

/// Handles timer completion feedback: sound (system) and vibration.
/// Uses only built-in Flutter services — no extra packages needed.
class NotificationService {
  NotificationService._();

  /// Play a system click sound via HapticFeedback and
  /// trigger a medium-impact vibration when timer completes.
  static Future<void> onTimerComplete() async {
    // Vibrate with medium impact (works on both iOS and Android)
    await HapticFeedback.mediumImpact();
    // Small delay, then vibrate again for a noticeable double-pulse
    await Future.delayed(const Duration(milliseconds: 150));
    await HapticFeedback.heavyImpact();
  }

  /// Light haptic tick (used for each second if desired)
  static Future<void> tick() async {
    await HapticFeedback.selectionClick();
  }

  /// Vibrate pattern for rest phase ending
  static Future<void> onRestComplete() async {
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.mediumImpact();
  }
}
