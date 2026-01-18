import 'dart:async';
import 'package:flutter_vibrate/flutter_vibrate.dart';

enum HapticsStrength { off, subtle, normal, strong }

extension HapticsStrengthX on HapticsStrength {
  String get id => name;

  static HapticsStrength fromId(String? id) {
    return HapticsStrength.values.firstWhere(
      (value) => value.name == id,
      orElse: () => HapticsStrength.subtle,
    );
  }
}

/// Centralized haptics with throttling and strength control.
class HapticsService {
  static bool? _canVibrate;
  static HapticsStrength _globalStrength = HapticsStrength.subtle;
  static final Map<String, DateTime> _lastFired = {};

  static void setGlobalStrength(HapticsStrength strength) {
    _globalStrength = strength;
  }

  static Future<bool> _ensureCanVibrate() async {
    _canVibrate ??= await Vibrate.canVibrate;
    return _canVibrate ?? false;
  }

  static bool _shouldFire(String key, Duration minInterval) {
    final now = DateTime.now();
    final last = _lastFired[key];
    if (last == null || now.difference(last) >= minInterval) {
      _lastFired[key] = now;
      return true;
    }
    return false;
  }

  static Future<void> _feedback(
    FeedbackType type, {
    String key = 'default',
    Duration minInterval = const Duration(milliseconds: 50),
    HapticsStrength? strength,
  }) async {
    final effectiveStrength = strength ?? _globalStrength;
    if (effectiveStrength == HapticsStrength.off) return;
    if (!_shouldFire(key, minInterval)) return;
    if (!await _ensureCanVibrate()) return;

    final mapped = _mapType(type, effectiveStrength);
    await Vibrate.feedback(mapped);
  }

  static FeedbackType _mapType(
    FeedbackType base,
    HapticsStrength strength,
  ) {
    switch (strength) {
      case HapticsStrength.off:
        return base;
      case HapticsStrength.subtle:
        return FeedbackType.light;
      case HapticsStrength.normal:
        return base;
      case HapticsStrength.strong:
        return FeedbackType.heavy;
    }
  }

  static Future<void> tap({HapticsStrength? strength}) => _feedback(
        FeedbackType.light,
        key: 'tap',
        minInterval: const Duration(milliseconds: 40),
        strength: strength,
      );

  static Future<void> selection({HapticsStrength? strength}) => _feedback(
        FeedbackType.selection,
        key: 'selection',
        minInterval: const Duration(milliseconds: 40),
        strength: strength,
      );

  static Future<void> scrubTick({HapticsStrength? strength}) => _feedback(
        FeedbackType.selection,
        key: 'scrub',
        minInterval: const Duration(milliseconds: 70),
        strength: strength,
      );

  static Future<void> nav({HapticsStrength? strength}) => _feedback(
        FeedbackType.medium,
        key: 'nav',
        minInterval: const Duration(milliseconds: 80),
        strength: strength,
      );

  static Future<void> wordTick({HapticsStrength? strength}) => _feedback(
        FeedbackType.selection,
        key: 'word',
        minInterval: const Duration(milliseconds: 120),
        strength: strength,
      );

  static Future<void> success({HapticsStrength? strength}) => _feedback(
        FeedbackType.success,
        key: 'success',
        minInterval: const Duration(milliseconds: 200),
        strength: strength,
      );
}
