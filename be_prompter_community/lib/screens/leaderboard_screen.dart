import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/components/tap_feedback.dart';

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);

    return Scaffold(
      backgroundColor: theme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(theme),
          SliverToBoxAdapter(child: _buildPodium(theme)),
          SliverPersistentHeader(
            pinned: true,
            delegate: _SliverAppBarDelegate(
              minHeight: 60,
              maxHeight: 60,
              child: _buildTabBar(theme),
            ),
          ),
          _buildLeaderboardList(theme),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildAppBar(AppThemeData theme) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: theme.background,
      elevation: 0,
      centerTitle: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => context.pop(),
      ),
      title: Text(
        '🏆 Top Creators',
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.syne(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: theme.textPrimary,
        ),
      ),
    );
  }

  Widget _buildPodium(AppThemeData theme) {
    return Container(
      height: 240,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildPodiumEntry(theme, 'Sarah K.', '2nd', '🥈', 160, theme.accentSecondary),
          _buildPodiumEntry(theme, 'Arjun M.', '1st', '🥇', 200, theme.accent),
          _buildPodiumEntry(theme, 'Elena R.', '3rd', '🥉', 140, theme.accentTertiary),
        ],
      ),
    );
  }

  Widget _buildPodiumEntry(AppThemeData theme, String name, String rank, String medal, double height, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildAvatarWithRing(theme, name, color),
        const SizedBox(height: 8),
        Text(name, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: theme.textPrimary)),
        const SizedBox(height: 4),
        Container(
          width: 80,
          height: height - 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color.withOpacity(0.8), color.withOpacity(0.2)],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(medal, style: const TextStyle(fontSize: 24)),
              Text(rank, style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarWithRing(AppThemeData theme, String name, Color color) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: 2)),
      child: CircleAvatar(
        radius: 24,
        backgroundColor: color.withOpacity(0.2),
        child: Text(name[0], style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildTabBar(AppThemeData theme) {
    return Container(
      color: theme.background,
      child: TabBar(
        controller: _tabController,
        indicatorColor: theme.accent,
        labelColor: theme.textPrimary,
        unselectedLabelColor: theme.textSecondary,
        labelStyle: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13),
        tabs: const [
          Tab(text: 'THIS WEEK'),
          Tab(text: 'ALL TIME'),
          Tab(text: 'BY CATEGORY'),
        ],
      ),
    );
  }

  Widget _buildLeaderboardList(AppThemeData theme) {
    final mockCreators = [
      {'name': 'Karan Dev', 'likes': '24.2k', 'prompts': 142, 'rank': 4, 'beCoins': 1250, 'trending': true},
      {'name': 'Sneha Arts', 'likes': '18.5k', 'prompts': 98, 'rank': 5, 'beCoins': 940, 'trending': true},
      {'name': 'Mike T.', 'likes': '12.1k', 'prompts': 76, 'rank': 6, 'beCoins': 810, 'trending': false},
      {'name': 'Alex R.', 'likes': '11.8k', 'prompts': 65, 'rank': 7, 'beCoins': 750, 'trending': true},
      {'name': 'Priya S.', 'likes': '9.4k', 'prompts': 54, 'rank': 8, 'beCoins': 620, 'trending': true},
      {'name': 'DesignPro', 'likes': '8.2k', 'prompts': 43, 'rank': 9, 'beCoins': 580, 'trending': false},
      {'name': 'PromptKing', 'likes': '7.1k', 'prompts': 39, 'rank': 10, 'beCoins': 490, 'trending': true},
    ];

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final creator = mockCreators[index];
          return _LeaderboardTile(creator: creator, index: index);
        },
        childCount: mockCreators.length,
      ),
    );
  }
}

class _LeaderboardTile extends ConsumerWidget {
  final Map<String, dynamic> creator;
  final int index;

  const _LeaderboardTile({required this.creator, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeDataProvider);

    return TapFeedback(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.border),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 30,
              child: Text(
                '#${creator['rank']}',
                style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.bold, color: theme.textSecondary),
              ),
            ),
            const SizedBox(width: 12),
            _buildAvatar(theme, creator['name']),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(creator['name'], style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 15, color: theme.textPrimary)),
                  Text('${creator['prompts']} prompts', style: TextStyle(fontSize: 11, color: theme.textSecondary)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Text(creator['likes'], style: GoogleFonts.syne(fontWeight: FontWeight.bold, fontSize: 13, color: theme.textPrimary)),
                    const SizedBox(width: 4),
                    Icon(Icons.favorite_rounded, color: theme.accentSecondary, size: 14),
                  ],
                ),
                Row(
                  children: [
                    if (creator['trending'])
                      const Icon(Icons.trending_up_rounded, color: Colors.green, size: 14),
                    const SizedBox(width: 4),
                    Text('${creator['beCoins']}', style: const TextStyle(fontSize: 11, color: Colors.amber, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 2),
                    const Text('🪙', style: TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(AppThemeData theme, String name) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [theme.accent.withOpacity(0.5), theme.accentSecondary.withOpacity(0.5)],
        ),
      ),
      child: Center(
        child: Text(name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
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
