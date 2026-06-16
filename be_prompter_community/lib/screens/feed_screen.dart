import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../models/prompt_post.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/prompt_card.dart';
import '../widgets/components/featured_card.dart';
import '../widgets/components/tap_feedback.dart';
import '../widgets/search_overlay.dart';
import '../widgets/components/theme_picker_sheet.dart';


class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  late ScrollController _scrollController;
  double _appBarProgress = 0.0;
  Category? _selectedCategory;
  List<PromptPost> _displayPosts = [];
  int _visibleCount = 0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    _loadData();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final offset = _scrollController.offset;
    final progress = (offset / 100).clamp(0.0, 1.0);
    if (progress != _appBarProgress) {
      setState(() => _appBarProgress = progress);
    }
  }

  void _loadData() {
    setState(() {
      _displayPosts = _selectedCategory == null 
          ? MockData.prompts 
          : MockData.byCategory(_selectedCategory!);
      _visibleCount = 0;
    });
    
    // Staggered entrance
    for (int i = 0; i < _displayPosts.length; i++) {
      Future.delayed(Duration(milliseconds: 100 * i), () {
        if (mounted) {
          setState(() => _visibleCount = i + 1);
        }
      });
    }
  }

  Future<void> _handleRefresh() async {
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 1500));
    _loadData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);
    final featuredPrompt = MockData.prompts.firstWhere((p) => p.id == 'p4', orElse: () => MockData.prompts.first);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: theme.accent,
        backgroundColor: theme.surface,
        edgeOffset: 120,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildAppBar(theme),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            
            // Stories Row (fades and moves with scroll)
            SliverOpacity(
              opacity: (1.2 - _appBarProgress).clamp(0.0, 1.0),
              sliver: SliverToBoxAdapter(child: _buildStoriesRow(theme)),
            ),
            
            // Category Chips (Pinned Header)
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                minHeight: 60,
                maxHeight: 60,
                child: _buildCategoryChips(theme),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // System 3: Feature 6: Daily Featured Prompt
            if (_selectedCategory == null)
              SliverToBoxAdapter(
                child: FeaturedCard(
                  prompt: featuredPrompt,
                  onTap: () => context.push('/prompt/${featuredPrompt.id}'),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),

            // Trending Section
            if (_selectedCategory == null)
              SliverToBoxAdapter(child: _buildTrendingSection(theme)),

            // Main Feed header
            _buildSectionHeader(theme, _selectedCategory == null ? 'FOR YOU' : 'RESULTS', 'Refine'),

            // Main Feed Items
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 120),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= _visibleCount) return const SizedBox.shrink();
                    final post = _displayPosts[index];
                    return AnimatedOpacity(
                      duration: const Duration(milliseconds: 500),
                      opacity: 1.0,
                      child: PromptCard(
                        prompt: post,
                        onTap: () => context.push('/prompt/${post.id}'),
                      ),
                    );
                  },
                  childCount: _displayPosts.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(AppThemeData theme) {
    final double titleSize = 24.0 - (4.0 * _appBarProgress);
    final double appBarOpacity = (0.2 + (0.75 * _appBarProgress)).clamp(0.0, 0.95);
    final blurSigma = 10.0 * _appBarProgress;

    return SliverAppBar(
      pinned: true,
      expandedHeight: 80,
      backgroundColor: theme.background.withOpacity(appBarOpacity),
      elevation: 0,
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: const FlexibleSpaceBar(),
        ),
      ),
      centerTitle: false,
      title: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 200),
        style: GoogleFonts.syne(
          fontSize: titleSize,
          fontWeight: FontWeight.w900,
          color: theme.textPrimary,
          letterSpacing: -0.5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Flexible(child: Text('BePrompter', overflow: TextOverflow.ellipsis)),
            if (_appBarProgress < 0.6) ...[
              const SizedBox(width: 8),
              _PulsingOnlineIndicator(color: theme.accent),
            ],
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.search_rounded, color: theme.textPrimary.withOpacity(0.7)),
          onPressed: () => showSearchOverlay(context),
        ),
        IconButton(
          icon: Icon(Icons.palette_outlined, color: theme.accent.withOpacity(0.8), size: 22),
          onPressed: () => showThemePicker(context),
        ),
        Stack(
          children: [
            IconButton(
              icon: Icon(Icons.notifications_none_rounded, color: theme.textPrimary.withOpacity(0.7)),
              onPressed: () => context.push('/notifications'),
            ),
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: theme.error, shape: BoxShape.circle),
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildStoriesRow(AppThemeData theme) {
    final authors = MockData.prompts.map((p) => p.authorName).toSet().toList();
    return Container(
      height: 100,
      margin: const EdgeInsets.only(top: 100), // Account for sticky appbar
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: authors.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: theme.gradientPrimary,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.background,
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: theme.surface,
                      child: Text(
                        authors[index][0],
                        style: TextStyle(color: theme.textPrimary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  authors[index].split(' ')[0],
                  style: GoogleFonts.inter(fontSize: 11, color: theme.textSecondary),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryChips(AppThemeData theme) {
    return Container(
      color: theme.background.withOpacity(0.8),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          _buildChip(theme, null, 'All'),
          ...Category.values.map((c) => _buildChip(theme, c, c.name.toUpperCase())),
        ],
      ),
    );
  }

  Widget _buildChip(AppThemeData theme, Category? cat, String label) {
    final isSelected = _selectedCategory == cat;
    return TapFeedback(
      onTap: () {
        setState(() {
          _selectedCategory = cat;
          _loadData();
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isSelected 
              ? LinearGradient(colors: theme.gradientPrimary)
              : null,
          color: isSelected ? null : theme.surfaceVariant,
          border: Border.all(
            color: isSelected ? Colors.white30 : theme.border,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : theme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildTrendingSection(AppThemeData theme) {
    final trending = MockData.trending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Row(
            children: [
              const Icon(Icons.whatshot_rounded, color: Colors.orange, size: 20),
              const SizedBox(width: 8),
              Text(
                'TRENDING NOW',
                style: GoogleFonts.syne(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: theme.textPrimary,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: trending.length,
            itemBuilder: (context, index) {
              final post = trending[index];
              return TapFeedback(
                onTap: () => context.push('/prompt/${post.id}'),
                child: Container(
                  width: 280,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: theme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.rocket_launch_rounded, color: theme.accent, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            post.category.name.toUpperCase(),
                            style: GoogleFonts.inter(fontSize: 10, color: theme.accent, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        post.title,
                        style: GoogleFonts.syne(fontSize: 15, fontWeight: FontWeight.bold, color: theme.textPrimary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Icon(Icons.favorite, color: theme.accentSecondary, size: 14),
                          const SizedBox(width: 4),
                          Text('${post.likesCount}K', style: TextStyle(fontSize: 12, color: theme.textSecondary)),
                          const Spacer(),
                          Text(
                            'View Prompt →',
                            style: GoogleFonts.inter(fontSize: 11, color: theme.textSecondary.withOpacity(0.5), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(AppThemeData theme, String title, String action) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 32, 20, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: theme.textSecondary.withOpacity(0.5),
                letterSpacing: 1.5,
              ),
            ),
            Text(
              action,
              style: TextStyle(fontSize: 12, color: theme.accent, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulsingOnlineIndicator extends StatefulWidget {
  final Color color;
  const _PulsingOnlineIndicator({required this.color});

  @override
  State<_PulsingOnlineIndicator> createState() => _PulsingOnlineIndicatorState();
}

class _PulsingOnlineIndicatorState extends State<_PulsingOnlineIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color,
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(1.0 - _controller.value),
                blurRadius: 4 + (8 * _controller.value),
                spreadRadius: 2 * _controller.value,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });
  final double minHeight;
  final double maxHeight;
  final Widget child;

  @override
  double get minExtent => minHeight;
  @override
  double get maxExtent => math.max(maxHeight, minHeight);

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}
