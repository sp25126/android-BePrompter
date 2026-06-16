import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';
import '../widgets/components/bp_theme_toggle.dart';
import '../widgets/components/tap_feedback.dart';
import '../providers/auth_provider.dart';
import '../widgets/edit_profile_sheet.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  double _headerOpacity = 1.0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      final offset = _scrollController.offset;
      setState(() {
        _headerOpacity = (1.0 - (offset / 200)).clamp(0.0, 1.0);
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Sign out?', style: GoogleFonts.syne(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('You\'ll need to sign in again to access your account.', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.white38))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(currentUserProvider.notifier).logout();
              context.go('/login');
            },
            child: const Text('Sign Out', style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: NestedScrollView(
        controller: _scrollController,
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(child: _buildHeader(theme, user)),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                minHeight: 50,
                maxHeight: 50,
                child: Container(
                  color: theme.background.withOpacity(0.9),
                  child: TabBar(
                    controller: _tabController,
                    indicatorColor: theme.accent,
                    indicatorWeight: 3,
                    labelColor: theme.textPrimary,
                    unselectedLabelColor: theme.textSecondary.withOpacity(0.5),
                    labelStyle: GoogleFonts.syne(fontWeight: FontWeight.bold, fontSize: 13),
                    tabs: const [
                      Tab(text: 'MY PROMPTS'),
                      Tab(text: 'ACHIEVEMENTS'),
                    ],
                  ),
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildMyPrompts(),
            _buildAchievements(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppThemeData theme, dynamic user) {
    // Parse avatar color
    Color avatarColorValue = theme.accent;
    if (user.avatarColor != null) {
      try {
        avatarColorValue = Color(int.parse(user.avatarColor, radix: 16));
      } catch (_) {}
    }

    final initials = user.displayName.split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase();

    return Opacity(
      opacity: _headerOpacity,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
        child: Column(
          children: [
            // Avatar with Gradient Ring
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [avatarColorValue, avatarColorValue.withOpacity(0.5)],
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: theme.surface,
                    child: Text(
                      initials,
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: theme.textPrimary),
                    ),
                  ),
                ),
                TapFeedback(
                  onTap: () => showEditProfileSheet(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.background, width: 3),
                    ),
                    child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              user.displayName,
              style: GoogleFonts.syne(fontSize: 26, fontWeight: FontWeight.w900, color: theme.textPrimary),
            ),
            Text(
              '@${user.username}',
              style: GoogleFonts.inter(fontSize: 14, color: theme.textSecondary),
            ),
            const SizedBox(height: 12),
            Text(
              user.bio.isEmpty ? 'No bio yet. Tap edit to add one.' : user.bio,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 13, color: theme.textSecondary.withOpacity(0.8), height: 1.5),
            ),
            const SizedBox(height: 24),
            
            // Stats Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatItem(theme, '${user.likedPromptIds.length}', 'Likes'),
                _buildStatItem(theme, '0', 'Prompts'), // Currently mock
                _buildStatItem(theme, '0', 'Followers'),
              ],
            ),
            const SizedBox(height: 24),

            // BeCoin Wallet Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: theme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.stars_rounded, color: Colors.amber, size: 28),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${user.beCoins} BC',
                        style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.bold, color: theme.textPrimary),
                      ),
                      Text(
                        'BECOIN BALANCE',
                        style: GoogleFonts.inter(fontSize: 10, color: theme.textSecondary.withOpacity(0.5), fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                    ],
                  ),
                  const Spacer(),
                  TapFeedback(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.accent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'TOP UP',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Theme Settings
            const BpThemeToggle(),
            
            const SizedBox(height: 12),
            _buildSettingsTile(theme, Icons.settings_rounded, 'Account Settings', onTap: () {}),
            const SizedBox(height: 12),
            _buildSettingsTile(theme, Icons.logout_rounded, 'Sign Out', onTap: _handleLogout, color: const Color(0xFFEF4444)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(AppThemeData theme, String val, String label) {
    return Column(
      children: [
        Text(
          val,
          style: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w900, color: theme.textPrimary),
        ),
        Text(
          label.toUpperCase(),
          style: GoogleFonts.inter(fontSize: 10, color: theme.textSecondary.withOpacity(0.5), fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
      ],
    );
  }

  Widget _buildSettingsTile(AppThemeData theme, IconData icon, String label, {required VoidCallback onTap, Color? color}) {
    final textColor = color ?? theme.textPrimary;
    return TapFeedback(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: color ?? theme.textSecondary, size: 20),
            const SizedBox(width: 12),
            Text(label, style: GoogleFonts.inter(fontSize: 14, color: textColor, fontWeight: FontWeight.w500)),
            const Spacer(),
            if (color == null) Icon(Icons.arrow_forward_ios_rounded, color: theme.textSecondary.withOpacity(0.5), size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildMyPrompts() {
    return const Center(child: Padding(padding: EdgeInsets.only(top: 40), child: Text('No prompts published yet.', style: TextStyle(color: Colors.white38))));
  }

  Widget _buildAchievements(AppThemeData theme) {
    final badges = [
      {'icon': '🔥', 'title': 'Early Adopter', 'desc': 'Joined in the alpha phase.'},
      {'icon': '💎', 'title': 'Fresh Face', 'desc': 'Created your first local account.'},
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.9,
      ),
      itemCount: badges.length,
      itemBuilder: (context, index) {
        final b = badges[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(b['icon']!, style: const TextStyle(fontSize: 32)),
              const SizedBox(height: 12),
              Text(
                b['title']!,
                style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.bold, color: theme.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                b['desc']!,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 10, color: theme.textSecondary),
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
