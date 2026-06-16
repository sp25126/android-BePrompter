import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';

/// The 7-segment horizontal pill theme selector.
/// Shows one dot per theme; active segment slides with an AnimatedPositioned pill.
class ThemeToggleSwitch extends ConsumerStatefulWidget {
  const ThemeToggleSwitch({super.key});

  @override
  ConsumerState<ThemeToggleSwitch> createState() => _ThemeToggleSwitchState();
}

class _ThemeToggleSwitchState extends ConsumerState<ThemeToggleSwitch> {
  static const _themes = AppThemeMode.values; // 7 themes

  // Visual identity of each theme
  static const _themeColors = {
    AppThemeMode.bePrompterOfficial: Color(0xFF7C3AED),
    AppThemeMode.cosmicDark:         Color(0xFF9333EA),
    AppThemeMode.midnightBlue:       Color(0xFF3B82F6),
    AppThemeMode.auroraGreen:        Color(0xFF10B981),
    AppThemeMode.sunsetWarm:         Color(0xFFF59E0B),
    AppThemeMode.pureLight:          Color(0xFFE2E2F0),
    AppThemeMode.nordIce:            Color(0xFF88C0D0),
  };

  static const _themeLabels = {
    AppThemeMode.bePrompterOfficial: '⭐',
    AppThemeMode.cosmicDark:         '🌌',
    AppThemeMode.midnightBlue:       '⚡',
    AppThemeMode.auroraGreen:        '💻',
    AppThemeMode.sunsetWarm:         '🌅',
    AppThemeMode.pureLight:          '☀️',
    AppThemeMode.nordIce:            '❄️',
  };

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(themeProvider);
    final theme = ref.watch(themeDataProvider);
    final activeIndex = _themes.indexOf(current);

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final segmentWidth = totalWidth / _themes.length;

        return Container(
          height: 52,
          decoration: BoxDecoration(
            color: theme.surfaceVariant,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: theme.border, width: 1),
          ),
          child: Stack(
            children: [
              // Sliding active pill
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                left: activeIndex * segmentWidth + 3,
                top: 3,
                bottom: 3,
                width: segmentWidth - 6,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: theme.gradientPrimary),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: theme.accentGlow.withOpacity(0.4),
                        blurRadius: 12,
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                ),
              ),
              // Theme segments
              Row(
                children: List.generate(_themes.length, (index) {
                  final mode = _themes[index];
                  final isActive = mode == current;
                  final color = _themeColors[mode]!;
                  final label = _themeLabels[mode]!;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        ref.read(themeProvider.notifier).setTheme(mode);
                      },
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: isActive ? 16 : 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                color: isActive ? Colors.white : color.withOpacity(0.4),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}
