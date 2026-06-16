import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../models/prompt_post.dart';
import '../data/mock_data.dart';
import '../widgets/prompt_card.dart';
import '../theme/app_theme.dart';
import '../widgets/components/tap_feedback.dart';
import '../providers/auth_provider.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);
    final user = ref.watch(currentUserProvider);

    final savedPrompts = user != null 
        ? MockData.prompts.where((p) => user.savedPromptIds.contains(p.id)).toList()
        : <PromptPost>[];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Library',
                    style: GoogleFonts.syne(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: theme.textPrimary,
                      letterSpacing: -1.5,
                    ),
                  ),
                  Text(
                    'Your saved collections and drafts.',
                    style: GoogleFonts.inter(fontSize: 14, color: theme.textSecondary.withOpacity(0.5)),
                  ),
                ],
              ),
            ),
          ),

          // Collections horizontal row
          SliverToBoxAdapter(
            child: _buildCollectionsRow(theme),
          ),

          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 32, 20, 12),
              child: Text(
                'SAVED PROMPTS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white24,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),

          // Saved List
          if (savedPrompts.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyState(theme),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 120),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final post = savedPrompts[index];
                    return PromptCard(
                      prompt: post,
                      onTap: () => context.push('/prompt/${post.id}'),
                    );
                  },
                  childCount: savedPrompts.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCollectionsRow(AppThemeData theme) {
    final collections = [
      {'title': 'Code Snippets', 'count': 0, 'color': Colors.blue},
      {'title': 'UI Designs', 'count': 0, 'color': theme.accent},
      {'title': 'Marketing', 'count': 0, 'color': Colors.teal},
      {'title': 'Drafts', 'count': 0, 'color': Colors.orange},
    ];

    return SizedBox(
      height: 140,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: collections.length,
        itemBuilder: (context, index) {
          final c = collections[index];
          return TapFeedback(
            onTap: () {},
            child: Container(
              width: 130,
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: theme.border),
                boxShadow: [
                  BoxShadow(color: (c['color'] as Color).withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(color: (c['color'] as Color).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.folder_rounded, color: c['color'] as Color, size: 18),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c['title'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text('${c['count']} items', style: TextStyle(fontSize: 11, color: theme.textSecondary.withOpacity(0.5))),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(AppThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.bookmark_border_rounded, size: 60, color: theme.textSecondary.withOpacity(0.1)),
        const SizedBox(height: 16),
        Text('No saved prompts yet', style: GoogleFonts.inter(color: theme.textSecondary.withOpacity(0.4), fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        TapFeedback(
          onTap: () => context.go('/explore'),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(color: theme.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: theme.accent.withOpacity(0.2))),
            child: Text('EXPLORE PROMPTS', style: TextStyle(color: theme.accent, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          ),
        ),
      ],
    );
  }
}
