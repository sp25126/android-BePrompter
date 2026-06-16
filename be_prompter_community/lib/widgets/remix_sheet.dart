import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../models/prompt_post.dart';
import '../theme/app_theme.dart';
import '../services/haptic_service.dart';
import 'components/tap_feedback.dart';

class RemixSheet extends ConsumerStatefulWidget {
  final PromptPost parentPrompt;
  const RemixSheet({super.key, required this.parentPrompt});

  @override
  ConsumerState<RemixSheet> createState() => _RemixSheetState();
}

class _RemixSheetState extends ConsumerState<RemixSheet> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.parentPrompt.body);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);

    return Container(
      padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 40),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: theme.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: theme.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.bolt_rounded, color: theme.accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('REMIXING PROMPT', style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w900, color: theme.textPrimary, letterSpacing: 1)),
                    Text('Based on "${widget.parentPrompt.title}"', style: TextStyle(fontSize: 10, color: theme.textSecondary.withOpacity(0.5))),
                  ],
                ),
              ),
              IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close_rounded, color: theme.textSecondary)),
            ],
          ),
          const SizedBox(height: 24),
          
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.background,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.border),
            ),
            child: TextField(
              controller: _controller,
              maxLines: 8,
              minLines: 4,
              autofocus: true,
              style: GoogleFonts.inter(color: theme.textPrimary, fontSize: 14, height: 1.5),
              decoration: const InputDecoration(border: InputBorder.none, hintText: 'Modify the prompt here...'),
            ),
          ),
          
          const SizedBox(height: 32),
          
          TapFeedback(
            onTap: () {
              HapticService.success();
              Navigator.pop(context);
              context.push('/create'); // Pre-fill create screen in full app
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: theme.gradientPrimary),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: theme.accent.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8)),
                ],
              ),
              child: Center(
                child: Text(
                  'PUBLISH REMIX',
                  style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void showRemixSheet(BuildContext context, PromptPost prompt) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => RemixSheet(parentPrompt: prompt),
  );
}
