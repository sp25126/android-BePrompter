import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/haptic_service.dart';
import 'components/tap_feedback.dart';

class ThemeSwitcherSheet extends ConsumerStatefulWidget {
  const ThemeSwitcherSheet({super.key});

  @override
  ConsumerState<ThemeSwitcherSheet> createState() => _ThemeSwitcherSheetState();
}

class _ThemeSwitcherSheetState extends ConsumerState<ThemeSwitcherSheet> {
  AppThemeMode? _previewMode;

  @override
  Widget build(BuildContext context) {
    final currentMode = ref.watch(themeProvider);
    final theme = ref.watch(themeDataProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: theme.surface.withOpacity(0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Choose Your Theme',
                style: GoogleFonts.syne(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: theme.textPrimary,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, color: theme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.6,
            ),
            itemCount: AppThemeMode.values.length,
            itemBuilder: (context, index) {
              final mode = AppThemeMode.values[index];
              return _ThemeCard(
                mode: mode,
                isActive: currentMode == mode,
                onTap: () async {
                  await ref.read(themeProvider.notifier).setTheme(mode);
                  Future.delayed(const Duration(milliseconds: 300), () {
                    if (mounted) Navigator.pop(context);
                  });
                },
                onLongPressStart: () => setState(() => _previewMode = mode),
                onLongPressEnd: () => setState(() => _previewMode = null),
              );
            },
          ),
          if (_previewMode != null) ...[
            const SizedBox(height: 16),
            Text(
              'Previewing: ${_previewMode!.name}',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: theme.accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  final AppThemeMode mode;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onLongPressStart;
  final VoidCallback onLongPressEnd;

  const _ThemeCard({
    required this.mode,
    required this.isActive,
    required this.onTap,
    required this.onLongPressStart,
    required this.onLongPressEnd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = AppThemeData.fromMode(mode);

    return TapFeedback(
      onTap: onTap,
      scaleTo: 0.96,
      child: GestureDetector(
        onLongPressStart: (_) {
          HapticService.tap();
          onLongPressStart();
        },
        onLongPressEnd: (_) => onLongPressEnd(),
        child: Container(
          decoration: BoxDecoration(
            color: theme.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive ? theme.accent : theme.border,
              width: isActive ? 2 : 1,
            ),
            boxShadow: isActive ? [
              BoxShadow(
                color: theme.accent.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              )
            ] : null,
          ),
          child: Stack(
            children: [
              // Preview Gradient on bottom
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 30,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                    gradient: LinearGradient(
                      colors: [
                        theme.accent.withOpacity(0.3),
                        theme.accentSecondary.withOpacity(0.3),
                        theme.accentTertiary.withOpacity(0.3),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatName(mode.name),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: theme.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        _Dot(color: theme.accent),
                        const SizedBox(width: 4),
                        _Dot(color: theme.accentSecondary),
                        const SizedBox(width: 4),
                        _Dot(color: theme.accentTertiary),
                      ],
                    ),
                  ],
                ),
              ),
              if (isActive)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: theme.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, size: 12, color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatName(String name) {
    final result = name.replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(0)}');
    return result[0].toUpperCase() + result.substring(1);
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  const _Dot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

void showThemeSwitcher(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => const ThemeSwitcherSheet(),
  );
}
