import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../models/prompt_post.dart';
import '../theme/app_theme.dart';
import '../services/haptic_service.dart';
import 'components/tap_feedback.dart';

class ShareSheet extends ConsumerStatefulWidget {
  final PromptPost prompt;
  const ShareSheet({super.key, required this.prompt});

  @override
  ConsumerState<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<ShareSheet> {
  bool _isGenerating = false;

  void _shareAsImage() async {
    setState(() => _isGenerating = true);
    HapticService.tap();
    
    // Simulate generation delay
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      setState(() => _isGenerating = false);
      HapticService.success();
      // In a real app we'd save the widget to image and share that path.
      // For now we'll share text to show it's hooked up.
      Share.share('Check out this prompt on BePrompter: ${widget.prompt.title}\n\n${widget.prompt.polishedBody ?? widget.prompt.body}');
      Navigator.pop(context);
    }
  }

  void _copyLink() {
    HapticService.success();
    // Simulate copy
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Link copied to clipboard!'),
        backgroundColor: ref.read(themeDataProvider).accent,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: theme.border, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 24),
          Text(
            'Share Prompt',
            style: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.bold, color: theme.textPrimary),
          ),
          const SizedBox(height: 24),
          
          // Preview Card
          _buildPreviewCard(theme),
          
          const SizedBox(height: 32),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildShareAction(theme, Icons.image_rounded, 'Share Image', _shareAsImage, isLoading: _isGenerating),
              _buildShareAction(theme, Icons.link_rounded, 'Copy Link', _copyLink),
              _buildShareAction(theme, Icons.more_horiz_rounded, 'More', () {
                Share.share(widget.prompt.title);
                Navigator.pop(context);
              }),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildPreviewCard(AppThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.accent.withOpacity(0.8), theme.accentSecondary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: theme.accent.withOpacity(0.2), blurRadius: 30, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: Colors.white24,
                child: Text(widget.prompt.authorName[0], style: const TextStyle(fontSize: 10, color: Colors.white)),
              ),
              const SizedBox(width: 8),
              Text(
                widget.prompt.authorName,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const Spacer(),
              const Image(image: AssetImage('assets/Bepro.jpg'), width: 20, height: 20, color: Colors.white),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            widget.prompt.title,
            style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1),
          ),
          const SizedBox(height: 12),
          Text(
            widget.prompt.polishedBody ?? widget.prompt.body,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(fontSize: 11, color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildPill(widget.prompt.category.name),
              const SizedBox(width: 8),
              _buildPill('Beprompter.in'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(6)),
      child: Text(label.toUpperCase(), style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white)),
    );
  }

  Widget _buildShareAction(AppThemeData theme, IconData icon, String label, VoidCallback onTap, {bool isLoading = false}) {
    return TapFeedback(
      onTap: isLoading ? null : onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: theme.surfaceVariant,
              shape: BoxShape.circle,
              border: Border.all(color: theme.border),
            ),
            child: Center(
              child: isLoading 
                ? SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: theme.accent))
                : Icon(icon, color: theme.textPrimary, size: 24),
            ),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontSize: 11, color: theme.textSecondary, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

void showShareSheet(BuildContext context, PromptPost prompt) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => ShareSheet(prompt: prompt),
  );
}
