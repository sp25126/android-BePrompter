import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../services/haptic_service.dart';
import 'tap_feedback.dart';

class SpeedDialMenu extends ConsumerStatefulWidget {
  final bool isOpen;
  final VoidCallback onClose;

  const SpeedDialMenu({
    super.key,
    required this.isOpen,
    required this.onClose,
  });

  @override
  ConsumerState<SpeedDialMenu> createState() => _SpeedDialMenuState();
}

class _SpeedDialMenuState extends ConsumerState<SpeedDialMenu> with TickerProviderStateMixin {
  late AnimationController _bloomController;

  @override
  void initState() {
    super.initState();
    _bloomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void didUpdateWidget(SpeedDialMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen) {
      _bloomController.forward();
    } else {
      _bloomController.reverse();
    }
  }

  @override
  void dispose() {
    _bloomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);
    
    if (!widget.isOpen && _bloomController.isDismissed) return const SizedBox.shrink();

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        // Scrim
        GestureDetector(
          onTap: widget.onClose,
          child: AnimatedBuilder(
            animation: _bloomController,
            builder: (context, child) => Container(
              color: Colors.black.withOpacity(0.5 * _bloomController.value),
            ),
          ),
        ),

        // Actions
        Positioned(
          bottom: 150, // Floating above navigation pill
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMenuItem(
                index: 2,
                icon: Icons.upload_rounded,
                label: 'Import Prompt',
                color: Colors.blueAccent,
                onTap: () {
                  widget.onClose();
                  _showImportDialog(context, theme);
                },
              ),
              const SizedBox(height: 16),
              _buildMenuItem(
                index: 1,
                icon: Icons.star_rounded,
                label: 'Daily Challenge',
                color: Colors.amber,
                onTap: () {
                  widget.onClose();
                  _showDailyChallenge(context, theme);
                },
              ),
              const SizedBox(height: 16),
              _buildMenuItem(
                index: 0,
                icon: Icons.edit_rounded,
                label: 'New Prompt',
                color: theme.accent,
                onTap: () {
                  widget.onClose();
                  context.push('/create');
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required int index,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    final step = 1.0 / 3.0;
    final begin = index * 0.1;
    final end = (index + 1) * step;
    
    final animation = CurvedAnimation(
      parent: _bloomController,
      curve: Interval(begin, end.clamp(0.0, 1.0), curve: Curves.elasticOut),
    );

    return ScaleTransition(
      scale: animation,
      child: FadeTransition(
        opacity: animation,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white10),
                ),
                child: Text(
                  label,
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              TapFeedback(
                onTap: onTap,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [color, color.withOpacity(0.6)]),
                    boxShadow: [
                      BoxShadow(color: color.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDailyChallenge(BuildContext context, AppThemeData theme) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: theme.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "🎯 TODAY'S CHALLENGE",
              style: GoogleFonts.syne(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.amber, letterSpacing: 1.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Write a prompt that helps someone learn a new skill in under 30 minutes using only questions (no instructions). Socratic method style.',
              style: GoogleFonts.inter(fontSize: 16, color: theme.textPrimary, height: 1.5),
            ),
            const SizedBox(height: 32),
            TapFeedback(
              onTap: () {
                Navigator.pop(context);
                context.push('/create');
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Colors.amber, Colors.orange]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    'ACCEPT CHALLENGE',
                    style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showImportDialog(BuildContext context, AppThemeData theme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: theme.border)),
        title: Text('Import Prompt', style: GoogleFonts.syne(color: theme.textPrimary, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 150,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: theme.background, borderRadius: BorderRadius.circular(12), border: Border.all(color: theme.border)),
              child: TextField(
                maxLines: 5,
                style: TextStyle(color: theme.textPrimary, fontSize: 13),
                decoration: const InputDecoration(hintText: 'Paste any text, prompt, or idea...', border: InputBorder.none, hintStyle: TextStyle(color: Colors.white24)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('CANCEL', style: TextStyle(color: theme.textSecondary))),
          TextButton(
            onPressed: () {
              HapticService.success();
              Navigator.pop(context);
              context.push('/create');
            },
            child: Text('ANALYZE & IMPORT', style: TextStyle(color: theme.accent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
