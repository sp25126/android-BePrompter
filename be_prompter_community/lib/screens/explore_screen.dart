import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../models/prompt_post.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/search_overlay.dart';
import '../widgets/components/tap_feedback.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> with TickerProviderStateMixin {
  int _visibleGridItems = 0;

  @override
  void initState() {
    super.initState();
    _animateEntrance();
  }

  void _animateEntrance() {
    for (int i = 0; i < Category.values.length; i++) {
      Future.delayed(Duration(milliseconds: 60 * i), () {
        if (mounted) setState(() => _visibleGridItems = i + 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildHeader(theme),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            sliver: _buildSearchTrigger(theme),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: _buildLeaderboardPromo(theme),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: _buildCategoryGrid(theme),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  Widget _buildHeader(AppThemeData theme) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 80, 20, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Explore',
              style: GoogleFonts.syne(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                color: theme.textPrimary,
                letterSpacing: -1.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Discover tools for your next big idea.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: theme.textSecondary.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchTrigger(AppThemeData theme) {
    return SliverToBoxAdapter(
      child: TapFeedback(
        onTap: () => showSearchOverlay(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: theme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.border),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: theme.accent, size: 22),
              const SizedBox(width: 12),
              Text(
                'Search prompts, tags, or models...',
                style: GoogleFonts.inter(fontSize: 14, color: theme.textSecondary.withOpacity(0.5)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderboardPromo(AppThemeData theme) {
    return SliverToBoxAdapter(
      child: TapFeedback(
        onTap: () => context.push('/leaderboard'),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [theme.accent.withOpacity(0.15), theme.accentSecondary.withOpacity(0.15)]),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.accent.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              const Text('🏆', style: TextStyle(fontSize: 32)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CREATOR LEADERBOARD', style: GoogleFonts.syne(fontSize: 11, fontWeight: FontWeight.w900, color: theme.accent, letterSpacing: 1)),
                    Text('See who is trending this week', style: TextStyle(fontSize: 13, color: theme.textPrimary, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 14, color: theme.accent),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryGrid(AppThemeData theme) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.1,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index >= _visibleGridItems) return const SizedBox.shrink();
          final category = Category.values[index];
          return _CategoryCard(category: category);
        },
        childCount: Category.values.length,
      ),
    );
  }
}

class _CategoryCard extends ConsumerWidget {
  final Category category;
  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeDataProvider);
    final gradient = _getCategoryGradient(category, theme);

    return TapFeedback(
      onTap: () {},
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [gradient[0].withOpacity(0.8), gradient[1].withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: gradient[0].withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -10,
              bottom: -10,
              child: Opacity(
                opacity: 0.2,
                child: Text(_getCategoryEmoji(category), style: const TextStyle(fontSize: 80)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(12)),
                    child: Text(_getCategoryEmoji(category), style: const TextStyle(fontSize: 20)),
                  ),
                  Text(
                    category.name.toUpperCase(),
                    style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _getCategoryGradient(Category cat, AppThemeData theme) {
    switch (cat) {
      case Category.coding: return [const Color(0xFF6366F1), const Color(0xFF4338CA)];
      case Category.art: return [const Color(0xFFEC4899), const Color(0xFFBE185D)];
      case Category.writing: return [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)];
      case Category.marketing: return [const Color(0xFF10B981), const Color(0xFF047857)];
      case Category.education: return [const Color(0xFFF59E0B), const Color(0xFFB45309)];
      case Category.business: return [const Color(0xFF8B5CF6), const Color(0xFF6D28D9)];
      case Category.productivity: return [const Color(0xFF06B6D4), const Color(0xFF0891B2)];
      case Category.research: return [const Color(0xFF94A3B8), const Color(0xFF475569)];
      default: return [theme.accent, theme.accentSecondary];
    }
  }

  String _getCategoryEmoji(Category cat) {
    switch (cat) {
      case Category.coding: return '💻';
      case Category.art: return '🎨';
      case Category.writing: return '✍️';
      case Category.marketing: return '🚀';
      case Category.education: return '🎓';
      case Category.business: return '💼';
      case Category.productivity: return '⚡';
      case Category.research: return '🔬';
      default: return '✨';
    }
  }
}
