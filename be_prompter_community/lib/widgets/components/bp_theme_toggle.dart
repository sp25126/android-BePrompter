import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../services/haptic_service.dart';
import 'tap_feedback.dart';
import 'theme_picker_sheet.dart';

class BpThemeToggle extends ConsumerWidget {
  const BpThemeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeDataProvider);
    final mode = ref.watch(themeProvider);

    return TapFeedback(
      onTap: () {
        HapticService.tap();
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          useRootNavigator: true,
          builder: (ctx) => ThemePickerSheet(
            onSelected: (selectedMode) {
              Future.microtask(() {
                if (Navigator.canPop(ctx)) Navigator.pop(ctx);
                ref.read(themeProvider.notifier).setTheme(selectedMode);
              });
            },
          ),
        );
      },
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.border),
          boxShadow: [
            BoxShadow(
              color: theme.accent.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            _buildThemeIcon(mode, theme),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme Appearance',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: theme.textPrimary,
                    ),
                  ),
                  Text(
                    _formatModeName(mode.name),
                    style: GoogleFonts.inter(fontSize: 11, color: theme.textSecondary),
                  ),
                ],
              ),
            ),
            Icon(Icons.unfold_more_rounded, color: theme.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeIcon(AppThemeMode mode, AppThemeData theme) {
    IconData icon;
    Color color = theme.accent;

    switch (mode) {
      case AppThemeMode.bePrompterOfficial:
        icon = Icons.stars_rounded;
        color = const Color(0xFF7C3AED);
        break;
      case AppThemeMode.cosmicDark:
        icon = Icons.auto_awesome_rounded;
        break;
      case AppThemeMode.midnightBlue:
        icon = Icons.dark_mode_rounded;
        break;
      case AppThemeMode.auroraGreen:
        icon = Icons.eco_rounded;
        break;
      case AppThemeMode.sunsetWarm:
        icon = Icons.wb_sunny_rounded;
        color = Colors.orange;
        break;
      case AppThemeMode.pureLight:
        icon = Icons.light_mode_rounded;
        break;
      case AppThemeMode.nordIce:
        icon = Icons.ac_unit_rounded;
        color = Colors.cyan;
        break;
    }

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }

  String _formatModeName(String name) {
    if (name == 'bePrompterOfficial') return 'BePrompter Official ⭐';
    final result = name.replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(0)}');
    return result[0].toUpperCase() + result.substring(1);
  }
}
