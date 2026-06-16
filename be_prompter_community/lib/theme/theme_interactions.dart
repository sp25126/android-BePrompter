import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_theme.dart';

/// Defines the complete interaction personality for a given theme.
/// All animation controllers throughout the app should use these values
/// instead of hardcoded constants.
class ThemeInteraction {
  final Duration tapDuration;
  final Duration tapReverseDuration;
  final double tapScale;
  final Curve tapCurve;

  final Duration cardEntranceDuration;
  final Curve cardEntranceCurve;
  final Offset cardEntranceOffset;
  final int cardStaggerMs;

  final Duration pageTransitionDuration;
  final Curve pageTransitionCurve;

  final Duration likeAnimDuration;
  final Duration saveAnimDuration;
  final Duration counterAnimDuration;

  final ScrollPhysics scrollPhysics;

  final bool hasParticles;
  final bool hasGlow;
  final bool hasBouncyCards;
  final bool hasScanLine;
  final bool hasGlitch;

  final Color rippleColor;

  final Future<void> Function() hapticTap;
  final Future<void> Function() hapticLike;
  final Future<void> Function() hapticSuccess;

  const ThemeInteraction({
    required this.tapDuration,
    required this.tapReverseDuration,
    required this.tapScale,
    required this.tapCurve,
    required this.cardEntranceDuration,
    required this.cardEntranceCurve,
    required this.cardEntranceOffset,
    required this.cardStaggerMs,
    required this.pageTransitionDuration,
    required this.pageTransitionCurve,
    required this.likeAnimDuration,
    required this.saveAnimDuration,
    required this.counterAnimDuration,
    required this.scrollPhysics,
    required this.hasParticles,
    required this.hasGlow,
    required this.hasBouncyCards,
    required this.hasScanLine,
    required this.hasGlitch,
    required this.rippleColor,
    required this.hapticTap,
    required this.hapticLike,
    required this.hapticSuccess,
  });

  static ThemeInteraction forTheme(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.bePrompterOfficial:
        return _bePrompterOfficial;
      case AppThemeMode.cosmicDark:
        return _cosmicDark;
      case AppThemeMode.midnightBlue:
        return _midnightBlue;
      case AppThemeMode.auroraGreen:
        return _auroraGreen;
      case AppThemeMode.sunsetWarm:
        return _sunsetWarm;
      case AppThemeMode.pureLight:
        return _pureLight;
      case AppThemeMode.nordIce:
        return _nordIce;
    }
  }

  // ─── bePrompterOfficial: Silky & Premium ───
  static final _bePrompterOfficial = ThemeInteraction(
    tapDuration:          const Duration(milliseconds: 80),
    tapReverseDuration:   const Duration(milliseconds: 120),
    tapScale:             0.97,
    tapCurve:             Curves.easeOut,
    cardEntranceDuration: const Duration(milliseconds: 380),
    cardEntranceCurve:    Curves.easeOutCubic,
    cardEntranceOffset:   const Offset(0, 0.04),
    cardStaggerMs:        60,
    pageTransitionDuration: const Duration(milliseconds: 280),
    pageTransitionCurve:    Curves.easeOutCubic,
    likeAnimDuration:     const Duration(milliseconds: 280),
    saveAnimDuration:     const Duration(milliseconds: 250),
    counterAnimDuration:  const Duration(milliseconds: 200),
    scrollPhysics:        const ClampingScrollPhysics(),
    hasParticles:         true,
    hasGlow:              true,
    hasBouncyCards:       false,
    hasScanLine:          false,
    hasGlitch:            false,
    rippleColor:          const Color(0xFF7C3AED),
    hapticTap:     () => HapticFeedback.selectionClick(),
    hapticLike:    () => HapticFeedback.lightImpact(),
    hapticSuccess: () => HapticFeedback.mediumImpact(),
  );

  // ─── cosmicDark: Elastic & Energetic ───
  static final _cosmicDark = ThemeInteraction(
    tapDuration:          const Duration(milliseconds: 60),
    tapReverseDuration:   const Duration(milliseconds: 200),
    tapScale:             0.94,
    tapCurve:             Curves.easeInOut,
    cardEntranceDuration: const Duration(milliseconds: 600),
    cardEntranceCurve:    Curves.elasticOut,
    cardEntranceOffset:   const Offset(0, 0.1),
    cardStaggerMs:        90,
    pageTransitionDuration: const Duration(milliseconds: 400),
    pageTransitionCurve:    Curves.elasticOut,
    likeAnimDuration:     const Duration(milliseconds: 400),
    saveAnimDuration:     const Duration(milliseconds: 350),
    counterAnimDuration:  const Duration(milliseconds: 300),
    scrollPhysics:        const BouncingScrollPhysics(),
    hasParticles:         true,
    hasGlow:              true,
    hasBouncyCards:       true,
    hasScanLine:          false,
    hasGlitch:            false,
    rippleColor:          const Color(0xFF7C3AED),
    hapticTap:     () => HapticFeedback.heavyImpact(),
    hapticLike:    () => HapticFeedback.mediumImpact(),
    hapticSuccess: () async {
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 60));
      await HapticFeedback.heavyImpact();
    },
  );

  // ─── midnightBlue: Electric & Sharp ───
  static final _midnightBlue = ThemeInteraction(
    tapDuration:          const Duration(milliseconds: 50),
    tapReverseDuration:   const Duration(milliseconds: 80),
    tapScale:             0.98,
    tapCurve:             Curves.linear,
    cardEntranceDuration: const Duration(milliseconds: 250),
    cardEntranceCurve:    Curves.linear,
    cardEntranceOffset:   const Offset(-0.05, 0),
    cardStaggerMs:        40,
    pageTransitionDuration: const Duration(milliseconds: 200),
    pageTransitionCurve:    Curves.linear,
    likeAnimDuration:     const Duration(milliseconds: 180),
    saveAnimDuration:     const Duration(milliseconds: 150),
    counterAnimDuration:  const Duration(milliseconds: 120),
    scrollPhysics:        const ClampingScrollPhysics(),
    hasParticles:         false,
    hasGlow:              true,
    hasBouncyCards:       false,
    hasScanLine:          true,
    hasGlitch:            false,
    rippleColor:          const Color(0xFF3B82F6),
    hapticTap: () async {
      await HapticFeedback.selectionClick();
      await Future.delayed(const Duration(milliseconds: 40));
      await HapticFeedback.selectionClick();
    },
    hapticLike:    () => HapticFeedback.lightImpact(),
    hapticSuccess: () => HapticFeedback.mediumImpact(),
  );

  // ─── auroraGreen: Matrix Hacker ───
  static final _auroraGreen = ThemeInteraction(
    tapDuration:          const Duration(milliseconds: 30),
    tapReverseDuration:   const Duration(milliseconds: 60),
    tapScale:             1.0, // No scale — border flash instead
    tapCurve:             Curves.linear,
    cardEntranceDuration: const Duration(milliseconds: 400),
    cardEntranceCurve:    Curves.linear,
    cardEntranceOffset:   Offset.zero, // Text types in, no offset
    cardStaggerMs:        80,
    pageTransitionDuration: const Duration(milliseconds: 100),
    pageTransitionCurve:    Curves.linear,
    likeAnimDuration:     const Duration(milliseconds: 250),
    saveAnimDuration:     const Duration(milliseconds: 300),
    counterAnimDuration:  const Duration(milliseconds: 400),
    scrollPhysics:        const ClampingScrollPhysics(),
    hasParticles:         true,
    hasGlow:              false,
    hasBouncyCards:       false,
    hasScanLine:          false,
    hasGlitch:            true,
    rippleColor:          const Color(0xFF10B981),
    hapticTap: () async {
      // Machine-gun triple tap
      for (int i = 0; i < 3; i++) {
        await HapticFeedback.lightImpact();
        await Future.delayed(const Duration(milliseconds: 50));
      }
    },
    hapticLike:    () => HapticFeedback.lightImpact(),
    hapticSuccess: () => HapticFeedback.mediumImpact(),
  );

  // ─── sunsetWarm: Golden Hour ───
  static final _sunsetWarm = ThemeInteraction(
    tapDuration:          const Duration(milliseconds: 120),
    tapReverseDuration:   const Duration(milliseconds: 200),
    tapScale:             0.96,
    tapCurve:             Curves.easeInOut,
    cardEntranceDuration: const Duration(milliseconds: 500),
    cardEntranceCurve:    Curves.easeIn,
    cardEntranceOffset:   Offset.zero, // Fade only
    cardStaggerMs:        100,
    pageTransitionDuration: const Duration(milliseconds: 350),
    pageTransitionCurve:    Curves.easeInOut,
    likeAnimDuration:     const Duration(milliseconds: 400),
    saveAnimDuration:     const Duration(milliseconds: 600),
    counterAnimDuration:  const Duration(milliseconds: 200),
    scrollPhysics:        const BouncingScrollPhysics(),
    hasParticles:         true,
    hasGlow:              true,
    hasBouncyCards:       false,
    hasScanLine:          false,
    hasGlitch:            false,
    rippleColor:          const Color(0xFFF59E0B),
    hapticTap:     () => HapticFeedback.lightImpact(),
    hapticLike:    () => HapticFeedback.lightImpact(),
    hapticSuccess: () => HapticFeedback.lightImpact(),
  );

  // ─── pureLight: iOS Minimal ───
  static final _pureLight = ThemeInteraction(
    tapDuration:          const Duration(milliseconds: 100),
    tapReverseDuration:   const Duration(milliseconds: 150),
    tapScale:             0.98,
    tapCurve:             Curves.easeOut,
    cardEntranceDuration: const Duration(milliseconds: 300),
    cardEntranceCurve:    Curves.easeOut,
    cardEntranceOffset:   const Offset(0, 0.02),
    cardStaggerMs:        50,
    pageTransitionDuration: const Duration(milliseconds: 350),
    pageTransitionCurve:    Curves.easeOut,
    likeAnimDuration:     const Duration(milliseconds: 200),
    saveAnimDuration:     const Duration(milliseconds: 250),
    counterAnimDuration:  const Duration(milliseconds: 150),
    scrollPhysics:        const ClampingScrollPhysics(),
    hasParticles:         false,
    hasGlow:              false,
    hasBouncyCards:       false,
    hasScanLine:          false,
    hasGlitch:            false,
    rippleColor:          const Color(0xFF7C3AED),
    hapticTap:     () => HapticFeedback.selectionClick(),
    hapticLike:    () async {}, // No haptics for likes
    hapticSuccess: () async {}, // No haptics for saves
  );

  // ─── nordIce: Calm Scandinavian ───
  static final _nordIce = ThemeInteraction(
    tapDuration:          const Duration(milliseconds: 150),
    tapReverseDuration:   const Duration(milliseconds: 250),
    tapScale:             0.97,
    tapCurve:             Curves.easeInOut,
    cardEntranceDuration: const Duration(milliseconds: 450),
    cardEntranceCurve:    Curves.easeOut,
    cardEntranceOffset:   const Offset(0, 0.06),
    cardStaggerMs:        120,
    pageTransitionDuration: const Duration(milliseconds: 400),
    pageTransitionCurve:    Curves.easeOut,
    likeAnimDuration:     const Duration(milliseconds: 300),
    saveAnimDuration:     const Duration(milliseconds: 600),
    counterAnimDuration:  const Duration(milliseconds: 350),
    scrollPhysics:        const BouncingScrollPhysics(),
    hasParticles:         true,
    hasGlow:              false,
    hasBouncyCards:       false,
    hasScanLine:          false,
    hasGlitch:            false,
    rippleColor:          const Color(0xFF88C0D0),
    hapticTap:     () => HapticFeedback.mediumImpact(),
    hapticLike:    () async {}, // Frost overlay, no haptic
    hapticSuccess: () async {}, // No haptics for saves
  );
}
