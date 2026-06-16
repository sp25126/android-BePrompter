import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../models/prompt_post.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../services/haptic_service.dart';
import '../widgets/components/tap_feedback.dart';
import '../widgets/share_sheet.dart';
import '../widgets/remix_sheet.dart';
import '../data/local_auth_db.dart';
import '../providers/auth_provider.dart';

class PromptDetailScreen extends ConsumerStatefulWidget {
  final String? id;
  const PromptDetailScreen({super.key, this.id});

  @override
  ConsumerState<PromptDetailScreen> createState() => _PromptDetailScreenState();
}

class _PromptDetailScreenState extends ConsumerState<PromptDetailScreen> {
  late PromptPost _prompt;
  int _rating = 0;
  bool _hasRated = false;

  @override
  void initState() {
    super.initState();
    _loadPrompt();
  }

  void _loadPrompt() {
    final id = widget.id ?? '';
    _prompt = MockData.prompts.firstWhere(
      (p) => p.id == id,
      orElse: () => MockData.prompts.first,
    );
  }

  Future<void> _toggleLike() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final wasLiked = user.likedPromptIds.contains(_prompt.id);
    await LocalAuthDb.toggleLike(user.id, _prompt.id);
    ref.read(currentUserProvider.notifier).refresh();
    
    if (!wasLiked) {
      HapticService.like();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _toggleSave() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final wasSaved = user.savedPromptIds.contains(_prompt.id);
    await LocalAuthDb.toggleSave(user.id, _prompt.id);
    ref.read(currentUserProvider.notifier).refresh();
    
    if (!wasSaved) {
      HapticService.save();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void _copyPrompt(AppThemeData theme) {
    Clipboard.setData(ClipboardData(text: _prompt.body));
    HapticService.success();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Prompt copied to clipboard!', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: theme.accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      ),
    );
  }

  int _calculateReadingTime(String text) {
    final words = text.split(' ').length;
    return (words / 200).ceil();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);
    final user = ref.watch(currentUserProvider);
    
    final isLiked = user?.likedPromptIds.contains(_prompt.id) ?? false;
    final isSaved = user?.savedPromptIds.contains(_prompt.id) ?? false;
    
    final readingTime = _calculateReadingTime(_prompt.body);

    return Scaffold(
      backgroundColor: theme.background,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildAppBar(theme),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAuthorInfo(theme),
                      const SizedBox(height: 32),
                      _buildActionButtons(theme, isLiked, isSaved),
                      const SizedBox(height: 40),
                      _buildHeaderInfo(theme, readingTime.toString()),
                      const SizedBox(height: 16),
                      _buildPromptContent(theme),
                      const SizedBox(height: 32),
                      _buildRatingSection(theme),
                      const SizedBox(height: 40),
                      _buildMetadata(theme),
                      const SizedBox(height: 48),
                      _buildCommentsHeader(theme),
                      const SizedBox(height: 16),
                      _buildMockComments(theme),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _buildBottomInput(theme),
        ],
      ),
    );
  }

  Widget _buildAppBar(AppThemeData theme) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: theme.background,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Hero(
          tag: 'prompt_${_prompt.id}',
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: theme.gradientCard,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.08,
                    child: const Image(
                      image: NetworkImage('https://www.transparenttextures.com/patterns/carbon-fibre.png'),
                      repeat: ImageRepeat.repeat,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 60,
                  left: 24,
                  right: 24,
                  child: Text(
                    _prompt.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.syne(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.1,
                      shadows: [
                        const Shadow(color: Colors.black45, offset: Offset(0, 4), blurRadius: 10),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 24,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          _prompt.aiModel.name.toUpperCase(),
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthorInfo(AppThemeData theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: theme.gradientPrimary)),
          child: CircleAvatar(
            radius: 22,
            backgroundColor: theme.surface,
            child: Text(_prompt.authorName[0], style: TextStyle(color: theme.accent, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _prompt.authorName,
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: theme.textPrimary),
            ),
            Text(
              'Top Creator • Delhi, IN',
              style: GoogleFonts.inter(fontSize: 12, color: theme.textSecondary.withOpacity(0.5)),
            ),
          ],
        ),
        const Spacer(),
        TapFeedback(
          onTap: () {
            HapticService.tap();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Following...')));
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: theme.accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.accent.withOpacity(0.3)),
            ),
            child: Text(
              'FOLLOW',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: theme.accent, letterSpacing: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(AppThemeData theme, bool isLiked, bool isSaved) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildDetailAction(theme, isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded, '${_prompt.likesCount + (isLiked ? 1 : 0)}', _toggleLike, isLiked ? theme.accentSecondary : null),
        _buildDetailAction(theme, Icons.bolt_rounded, 'REMIX', () => showRemixSheet(context, _prompt), theme.accent),
        _buildDetailAction(theme, Icons.chat_bubble_outline_rounded, '244', () {}),
        _buildDetailAction(theme, isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, 'SAVE', _toggleSave, isSaved ? theme.accent : null),
        _buildDetailAction(theme, Icons.ios_share_rounded, 'SHARE', () => showShareSheet(context, _prompt)),
      ],
    );
  }

  Widget _buildDetailAction(AppThemeData theme, IconData icon, String label, VoidCallback onTap, [Color? activeColor]) {
    return TapFeedback(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: activeColor ?? theme.textSecondary.withOpacity(0.5), size: 24),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: activeColor ?? theme.textSecondary.withOpacity(0.5), letterSpacing: 0.5)),
        ],
      ),
    );
  }

  Widget _buildHeaderInfo(AppThemeData theme, String readingTime) {
    return Row(
      children: [
        Text(
          'THE PROMPT',
          style: GoogleFonts.syne(fontSize: 14, fontWeight: FontWeight.w900, color: theme.textPrimary, letterSpacing: 1),
        ),
        const Spacer(),
        Icon(Icons.timer_outlined, size: 14, color: theme.textSecondary.withOpacity(0.5)),
        const SizedBox(width: 4),
        Text(
          '$readingTime min read',
          style: TextStyle(fontSize: 11, color: theme.textSecondary.withOpacity(0.5), fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildPromptContent(AppThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: theme.border),
        boxShadow: [
          BoxShadow(color: theme.accent.withOpacity(0.05), blurRadius: 40, offset: const Offset(0, 10)),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(
                _prompt.body,
                style: GoogleFonts.inter(fontSize: 16, color: theme.textPrimary.withOpacity(0.9), height: 1.7, letterSpacing: 0.1),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Container(width: 30, height: 1, color: theme.accent.withOpacity(0.3)),
                  const SizedBox(width: 12),
                  const Text('AI GENERATED', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.white24, letterSpacing: 1)),
                ],
              ),
            ],
          ),
          Positioned(
            top: -10,
            right: -10,
            child: IconButton(
              onPressed: () => _copyPrompt(theme),
              icon: Icon(Icons.copy_all_rounded, color: theme.accent.withOpacity(0.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingSection(AppThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            _hasRated ? 'THANKS FOR RATING!' : 'RATE THIS PROMPT',
            style: GoogleFonts.syne(fontSize: 11, fontWeight: FontWeight.w900, color: theme.textSecondary.withOpacity(0.5), letterSpacing: 1),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final active = index < _rating;
              return TapFeedback(
                onTap: _hasRated ? null : () {
                  setState(() {
                    _rating = index + 1;
                    _hasRated = true;
                  });
                  HapticService.success();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    active ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: active ? Colors.amber : theme.textSecondary.withOpacity(0.3),
                    size: 32,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadata(AppThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMetaItem(theme, 'Author Rating', '4.9/5.0 Stars'),
        const SizedBox(height: 12),
        _buildMetaItem(theme, 'Verified By', 'BePrompter Elite'),
        const SizedBox(height: 24),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _prompt.tags.map((tag) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: theme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: theme.border),
            ),
            child: Text('#$tag', style: TextStyle(color: theme.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildMetaItem(AppThemeData theme, String label, String val) {
    return Row(
      children: [
        Text('$label: ', style: TextStyle(fontSize: 13, color: theme.textSecondary.withOpacity(0.5), fontWeight: FontWeight.bold)),
        Text(val, style: TextStyle(fontSize: 13, color: theme.textPrimary, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildCommentsHeader(AppThemeData theme) {
    return Row(
      children: [
        Text('COMMENTS', style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.w900, color: theme.textPrimary)),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: theme.surface, borderRadius: BorderRadius.circular(8)),
          child: Text('244', style: TextStyle(color: theme.accent, fontSize: 10, fontWeight: FontWeight.w900)),
        ),
      ],
    );
  }

  Widget _buildMockComments(AppThemeData theme) {
    final mockComments = [
      {'user': 'Arjun Mehta', 'text': 'This is a game changer for my workflow. The clarity is insane!'},
      {'user': 'Sara K.', 'text': 'Does this work well with Midjourney v6?'},
    ];
    return Column(
      children: mockComments.map((c) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(radius: 16, backgroundColor: theme.surfaceVariant, child: Text(c['user']![0], style: TextStyle(color: theme.textPrimary, fontSize: 11, fontWeight: FontWeight.bold))),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c['user']!, style: TextStyle(color: theme.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(c['text']!, style: TextStyle(color: theme.textSecondary, fontSize: 13, height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildBottomInput(AppThemeData theme) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            decoration: BoxDecoration(
              color: theme.background.withOpacity(0.8),
              border: Border(top: BorderSide(color: theme.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.surface,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: theme.border),
                    ),
                    child: TextField(
                      style: TextStyle(color: theme.textPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Add a thought...',
                        hintStyle: TextStyle(color: theme.textSecondary.withOpacity(0.3)),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                TapFeedback(
                  onTap: () {
                    HapticService.success();
                    FocusScope.of(context).unfocus();
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: theme.accent, shape: BoxShape.circle),
                    child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
