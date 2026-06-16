import 'package:flutter/services.dart';

class HapticService {
  static Future<void> tap() => HapticFeedback.selectionClick();
  static Future<void> like() => HapticFeedback.lightImpact();
  static Future<void> save() => HapticFeedback.mediumImpact();
  static Future<void> error() => HapticFeedback.heavyImpact();
  static Future<void> success() async {
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.lightImpact();
  }
  static Future<void> navigate() => HapticFeedback.selectionClick();
  static Future<void> light() => HapticFeedback.lightImpact();
}
