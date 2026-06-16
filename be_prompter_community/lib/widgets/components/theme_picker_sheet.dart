import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

/// A standalone bottom sheet for picking any of the 7 themes.
/// Can be shown from any screen without importing private widgets from main.dart.
class ThemePickerSheet extends ConsumerWidget {
  final void Function(AppThemeMode mode)? onSelected;
  const ThemePickerSheet({super.key, this.onSelected});

  static const _themeEmojis = {
    AppThemeMode.bePrompterOfficial: '⭐',
    AppThemeMode.cosmicDark:         '🌌',
    AppThemeMode.midnightBlue:       '⚡',
    AppThemeMode.auroraGreen:        '💻',
    AppThemeMode.sunsetWarm:         '🌅',
    AppThemeMode.pureLight:          '☀️',
    AppThemeMode.nordIce:            '❄️',
  };

  static const _themeNames = {
    AppThemeMode.bePrompterOfficial: 'Official',
    AppThemeMode.cosmicDark:         'Cosmic Dark',
    AppThemeMode.midnightBlue:       'Midnight Blue',
    AppThemeMode.auroraGreen:        'Aurora Green',
    AppThemeMode.sunsetWarm:         'Sunset Warm',
    AppThemeMode.pureLight:          'Pure Light',
    AppThemeMode.nordIce:            'Nord Ice',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeDataProvider);
    final current = ref.watch(themeProvider);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36, height: 4,
            decoration: BoxDecoration(color: theme.border, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 20),
          Text(
            'CHOOSE THEME',
            style: GoogleFonts.syne(fontSize: 11, fontWeight: FontWeight.w900, color: theme.textSecondary, letterSpacing: 1.5),
          ),
          const SizedBox(height: 16),
          ...AppThemeMode.values.map((mode) {
            final isActive = mode == current;
            final modeTheme = AppThemeData.fromMode(mode);
            return GestureDetector(
              onTap: () {
                Navigator.pop(context);
                ref.read(themeProvider.notifier).setTheme(mode);
                onSelected?.call(mode);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isActive ? modeTheme.accent.withOpacity(0.08) : theme.surfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isActive ? modeTheme.accent.withOpacity(0.4) : theme.border),
                ),
                child: Row(
                  children: [
                    Text(_themeEmojis[mode]!, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 14),
                    Text(
                      _themeNames[mode]!,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isActive ? modeTheme.accent : theme.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 16, height: 16,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: modeTheme.gradientPrimary),
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (isActive) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.check_circle_rounded, color: modeTheme.accent, size: 18),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Convenience function to show the theme picker as a modal bottom sheet.
void showThemePicker(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => const ThemePickerSheet(),
  );
}
