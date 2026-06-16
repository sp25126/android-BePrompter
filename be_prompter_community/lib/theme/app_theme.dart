import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// bePrompterOfficial is FIRST → index 0 → it is the default
enum AppThemeMode {
  bePrompterOfficial,
  cosmicDark,
  midnightBlue,
  auroraGreen,
  sunsetWarm,
  pureLight,
  nordIce,
}

class AppThemeData {
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color surfaceGlass;
  final Color accent;
  final Color accentSecondary;
  final Color accentTertiary;
  final Color accentGlow;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color border;
  final Color borderActive;
  final Color success;
  final Color error;
  final List<Color> gradientPrimary;
  final List<Color> gradientSecondary;
  final List<Color> gradientCard;
  final List<Color> gradientHero;
  // bePrompterOfficial-specific (used throughout app when in that theme)
  final Color promptBodyBg;
  final Color tagBg;
  final Color tagBorder;
  final Color shimmerBase;
  final Color shimmerHighlight;

  const AppThemeData({
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.surfaceGlass,
    required this.accent,
    required this.accentSecondary,
    required this.accentTertiary,
    required this.accentGlow,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.border,
    required this.borderActive,
    required this.success,
    required this.error,
    required this.gradientPrimary,
    required this.gradientSecondary,
    required this.gradientCard,
    required this.gradientHero,
    required this.promptBodyBg,
    required this.tagBg,
    required this.tagBorder,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  // ─── bePrompterOfficial — THE SIGNATURE THEME ───
  static final bePrompterOfficial = AppThemeData(
    background:        const Color(0xFF09091A),
    surface:           const Color(0xFF11112A),
    surfaceVariant:    const Color(0xFF0D0D22),
    surfaceGlass:      const Color(0xFF1A1A35),
    accent:            const Color(0xFF7C3AED),
    accentSecondary:   const Color(0xFFD946EF),
    accentTertiary:    const Color(0xFF4F46E5),
    accentGlow:        const Color(0xFF7C3AED),
    textPrimary:       const Color(0xFFFFFFFF),
    textSecondary:     const Color(0xFFB8B8D8),
    textHint:          const Color(0xFF4A4A7A),
    border:            const Color(0xFF7C3AED).withOpacity(0.18),
    borderActive:      const Color(0xFF7C3AED).withOpacity(0.60),
    success:           const Color(0xFF22C55E),
    error:             const Color(0xFFEF4444),
    gradientPrimary:   const [Color(0xFF7C3AED), Color(0xFF4F46E5)],
    gradientSecondary: const [Color(0xFF7C3AED), Color(0xFFD946EF)],
    gradientCard:      const [Color(0xFF1A1A35), Color(0xFF11112A)],
    gradientHero:      const [Color(0xFF7C3AED), Color(0xFF4F46E5), Color(0xFF09091A)],
    promptBodyBg:      const Color(0xFF0D0D22),
    tagBg:             const Color(0xFF7C3AED).withOpacity(0.12),
    tagBorder:         const Color(0xFF7C3AED).withOpacity(0.30),
    shimmerBase:       const Color(0xFF1A1A35),
    shimmerHighlight:  const Color(0xFF252545),
  );

  // ─── cosmicDark ───
  static final cosmicDark = AppThemeData(
    background:        const Color(0xFF0D0D0D),
    surface:           const Color(0xFF13131F),
    surfaceVariant:    const Color(0xFF0A0A1A),
    surfaceGlass:      const Color(0xFF18182A),
    accent:            const Color(0xFF7C3AED),
    accentSecondary:   const Color(0xFFEC4899),
    accentTertiary:    const Color(0xFF4F46E5),
    accentGlow:        const Color(0xFF7C3AED),
    textPrimary:       const Color(0xFFFFFFFF),
    textSecondary:     const Color(0xFFAAAACC),
    textHint:          const Color(0xFF44446A),
    border:            const Color(0x14FFFFFF),
    borderActive:      const Color(0xFF7C3AED),
    success:           const Color(0xFF22C55E),
    error:             const Color(0xFFEF4444),
    gradientPrimary:   const [Color(0xFF7C3AED), Color(0xFF4F46E5)],
    gradientSecondary: const [Color(0xFF7C3AED), Color(0xFFEC4899)],
    gradientCard:      const [Color(0xFF7C3AED), Color(0xFFEC4899)],
    gradientHero:      const [Color(0xFF7C3AED), Color(0xFF4F46E5), Color(0xFF0D0D0D)],
    promptBodyBg:      const Color(0xFF0A0A1A),
    tagBg:             const Color(0xFF7C3AED).withOpacity(0.10),
    tagBorder:         const Color(0xFF7C3AED).withOpacity(0.25),
    shimmerBase:       const Color(0xFF13131F),
    shimmerHighlight:  const Color(0xFF1E1E30),
  );

  // ─── midnightBlue ───
  static final midnightBlue = AppThemeData(
    background:        const Color(0xFF080C14),
    surface:           const Color(0xFF0F1623),
    surfaceVariant:    const Color(0xFF0A1020),
    surfaceGlass:      const Color(0xFF141E2E),
    accent:            const Color(0xFF3B82F6),
    accentSecondary:   const Color(0xFF06B6D4),
    accentTertiary:    const Color(0xFF8B5CF6),
    accentGlow:        const Color(0xFF3B82F6),
    textPrimary:       const Color(0xFFE8F0FF),
    textSecondary:     const Color(0xFF8899BB),
    textHint:          const Color(0xFF334466),
    border:            const Color(0x12FFFFFF),
    borderActive:      const Color(0xFF3B82F6),
    success:           const Color(0xFF10B981),
    error:             const Color(0xFFF87171),
    gradientPrimary:   const [Color(0xFF3B82F6), Color(0xFF06B6D4)],
    gradientSecondary: const [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
    gradientCard:      const [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
    gradientHero:      const [Color(0xFF3B82F6), Color(0xFF06B6D4), Color(0xFF080C14)],
    promptBodyBg:      const Color(0xFF0A1020),
    tagBg:             const Color(0xFF3B82F6).withOpacity(0.10),
    tagBorder:         const Color(0xFF3B82F6).withOpacity(0.25),
    shimmerBase:       const Color(0xFF0F1623),
    shimmerHighlight:  const Color(0xFF162030),
  );

  // ─── auroraGreen ───
  static final auroraGreen = AppThemeData(
    background:        const Color(0xFF030A06),
    surface:           const Color(0xFF0A1410),
    surfaceVariant:    const Color(0xFF071009),
    surfaceGlass:      const Color(0xFF0D1A12),
    accent:            const Color(0xFF10B981),
    accentSecondary:   const Color(0xFF34D399),
    accentTertiary:    const Color(0xFF6EE7B7),
    accentGlow:        const Color(0xFF10B981),
    textPrimary:       const Color(0xFFECFDF5),
    textSecondary:     const Color(0xFF6EE7B7),
    textHint:          const Color(0xFF1A4D33),
    border:            const Color(0xFF10B981).withOpacity(0.15),
    borderActive:      const Color(0xFF10B981),
    success:           const Color(0xFF10B981),
    error:             const Color(0xFFEF4444),
    gradientPrimary:   const [Color(0xFF10B981), Color(0xFF34D399)],
    gradientSecondary: const [Color(0xFF10B981), Color(0xFF06B6D4)],
    gradientCard:      const [Color(0xFF10B981), Color(0xFF06B6D4)],
    gradientHero:      const [Color(0xFF10B981), Color(0xFF34D399), Color(0xFF030A06)],
    promptBodyBg:      const Color(0xFF071009),
    tagBg:             const Color(0xFF10B981).withOpacity(0.10),
    tagBorder:         const Color(0xFF10B981).withOpacity(0.25),
    shimmerBase:       const Color(0xFF0A1410),
    shimmerHighlight:  const Color(0xFF111E18),
  );

  // ─── sunsetWarm ───
  static final sunsetWarm = AppThemeData(
    background:        const Color(0xFF0D0906),
    surface:           const Color(0xFF1A1208),
    surfaceVariant:    const Color(0xFF100E07),
    surfaceGlass:      const Color(0xFF1E160A),
    accent:            const Color(0xFFF59E0B),
    accentSecondary:   const Color(0xFFEC4899),
    accentTertiary:    const Color(0xFFEF4444),
    accentGlow:        const Color(0xFFF59E0B),
    textPrimary:       const Color(0xFFFFFBF0),
    textSecondary:     const Color(0xFFD4A44C),
    textHint:          const Color(0xFF5C4020),
    border:            const Color(0xFF8B5CF6).withOpacity(0.10),
    borderActive:      const Color(0xFFF59E0B),
    success:           const Color(0xFF84CC16),
    error:             const Color(0xFFEF4444),
    gradientPrimary:   const [Color(0xFFF59E0B), Color(0xFFEC4899)],
    gradientSecondary: const [Color(0xFFEF4444), Color(0xFFF59E0B)],
    gradientCard:      const [Color(0xFFEF4444), Color(0xFFF59E0B)],
    gradientHero:      const [Color(0xFFF59E0B), Color(0xFFEC4899), Color(0xFF0D0906)],
    promptBodyBg:      const Color(0xFF100E07),
    tagBg:             const Color(0xFFF59E0B).withOpacity(0.10),
    tagBorder:         const Color(0xFFF59E0B).withOpacity(0.25),
    shimmerBase:       const Color(0xFF1A1208),
    shimmerHighlight:  const Color(0xFF221810),
  );

  // ─── pureLight ───
  static final pureLight = AppThemeData(
    background:        const Color(0xFFF8F7FF),
    surface:           const Color(0xFFFFFFFF),
    surfaceVariant:    const Color(0xFFF0EEFF),
    surfaceGlass:      const Color(0xFFEFEEFF),
    accent:            const Color(0xFF7C3AED),
    accentSecondary:   const Color(0xFFEC4899),
    accentTertiary:    const Color(0xFF4F46E5),
    accentGlow:        const Color(0xFF7C3AED),
    textPrimary:       const Color(0xFF0D0D1A),
    textSecondary:     const Color(0xFF444466),
    textHint:          const Color(0xFF9999BB),
    border:            const Color(0xFF000000).withOpacity(0.07),
    borderActive:      const Color(0xFF7C3AED),
    success:           const Color(0xFF16A34A),
    error:             const Color(0xFFDC2626),
    gradientPrimary:   const [Color(0xFF7C3AED), Color(0xFF4F46E5)],
    gradientSecondary: const [Color(0xFF7C3AED), Color(0xFFEC4899)],
    gradientCard:      const [Color(0xFF7C3AED), Color(0xFFEC4899)],
    gradientHero:      const [Color(0xFF7C3AED), Color(0xFF4F46E5), Color(0xFFF8F7FF)],
    promptBodyBg:      const Color(0xFFF0EEFF),
    tagBg:             const Color(0xFF7C3AED).withOpacity(0.08),
    tagBorder:         const Color(0xFF7C3AED).withOpacity(0.20),
    shimmerBase:       const Color(0xFFEEEEFF),
    shimmerHighlight:  const Color(0xFFFFFFFF),
  );

  // ─── nordIce ───
  static final nordIce = AppThemeData(
    background:        const Color(0xFF1A1D23),
    surface:           const Color(0xFF222732),
    surfaceVariant:    const Color(0xFF1C2030),
    surfaceGlass:      const Color(0xFF252B3A),
    accent:            const Color(0xFF88C0D0),
    accentSecondary:   const Color(0xFFB48EAD),
    accentTertiary:    const Color(0xFF81A1C1),
    accentGlow:        const Color(0xFF88C0D0),
    textPrimary:       const Color(0xFFECEFF4),
    textSecondary:     const Color(0xFF9AADBE),
    textHint:          const Color(0xFF4C5A6A),
    border:            const Color(0xFFECEFF4).withOpacity(0.08),
    borderActive:      const Color(0xFF88C0D0),
    success:           const Color(0xFFA3BE8C),
    error:             const Color(0xFFBF616A),
    gradientPrimary:   const [Color(0xFF88C0D0), Color(0xFF81A1C1)],
    gradientSecondary: const [Color(0xFFB48EAD), Color(0xFF88C0D0)],
    gradientCard:      const [Color(0xFFB48EAD), Color(0xFF88C0D0)],
    gradientHero:      const [Color(0xFF88C0D0), Color(0xFF81A1C1), Color(0xFF1A1D23)],
    promptBodyBg:      const Color(0xFF1C2030),
    tagBg:             const Color(0xFF88C0D0).withOpacity(0.10),
    tagBorder:         const Color(0xFF88C0D0).withOpacity(0.25),
    shimmerBase:       const Color(0xFF222732),
    shimmerHighlight:  const Color(0xFF2C3345),
  );

  static AppThemeData fromMode(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.bePrompterOfficial: return bePrompterOfficial;
      case AppThemeMode.cosmicDark:         return cosmicDark;
      case AppThemeMode.midnightBlue:       return midnightBlue;
      case AppThemeMode.auroraGreen:        return auroraGreen;
      case AppThemeMode.sunsetWarm:         return sunsetWarm;
      case AppThemeMode.pureLight:          return pureLight;
      case AppThemeMode.nordIce:            return nordIce;
    }
  }
}

class ThemeNotifier extends Notifier<AppThemeMode> {
  static const _key = 'app_theme_mode';

  @override
  AppThemeMode build() {
    // Initial state defaults to bePrompterOfficial, loads prefs asynchronously
    _loadFromPrefs();
    return AppThemeMode.bePrompterOfficial;
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final modeName = prefs.getString(_key);
    if (modeName != null) {
      try {
        state = AppThemeMode.values.byName(modeName);
      } catch (_) {
        // saved theme name not found (e.g., old enum value) — keep default
      }
    }
  }

  Future<void> setTheme(AppThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, AppThemeMode>(() {
  return ThemeNotifier();
});

final themeDataProvider = Provider<AppThemeData>((ref) {
  final mode = ref.watch(themeProvider);
  return AppThemeData.fromMode(mode);
});

extension ThemeExtension on BuildContext {
  AppThemeData get t => ProviderScope.containerOf(this).read(themeDataProvider);
}
