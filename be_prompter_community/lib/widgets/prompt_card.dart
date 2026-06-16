import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/prompt_post.dart';
import '../data/local_auth_db.dart';
import '../providers/auth_provider.dart';

extension IntFormatK on int {
  String formatK() {
    if (this >= 1000) {
      return '${(this / 1000).toStringAsFixed(1)}k';
    }
    return '$this';
  }
}

class PromptCard extends ConsumerStatefulWidget {
  final PromptPost prompt;
  final VoidCallback onTap;

  const PromptCard({
    super.key,
    required this.prompt,
    required this.onTap,
  });

  @override
  ConsumerState<PromptCard> createState() => _PromptCardState();
}

class _PromptCardState extends ConsumerState<PromptCard> with TickerProviderStateMixin {
  late AnimationController _likeAnimController;
  late AnimationController _saveAnimController;
  late Animation<double> _likeScale;
  late Animation<double> _saveScale;

  final List<_Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    _likeAnimController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _saveAnimController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));

    _likeScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.6), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.6, end: 0.8), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.1), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 25),
    ]).animate(_likeAnimController);

    _saveScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 50),
    ]).animate(_saveAnimController);
  }

  @override
  void dispose() {
    _likeAnimController.dispose();
    _saveAnimController.dispose();
    super.dispose();
  }

  Future<void> _handleLike() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final wasLiked = user.likedPromptIds.contains(widget.prompt.id);
    if (!wasLiked) {
      _likeAnimController.forward(from: 0);
      _emitParticles();
      HapticFeedback.lightImpact();
    }
    
    await LocalAuthDb.toggleLike(user.id, widget.prompt.id);
    ref.read(currentUserProvider.notifier).refresh();
  }

  void _emitParticles() {
    final random = math.Random();
    for (int i = 0; i < 6; i++) {
      final angle = (i * 60 + random.nextInt(20)) * math.pi / 180;
      _particles.add(_Particle(angle: angle, startTime: DateTime.now()));
    }
  }

  Future<void> _handleSave() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final wasSaved = user.savedPromptIds.contains(widget.prompt.id);
    if (!wasSaved) {
      _saveAnimController.forward(from: 0);
      HapticFeedback.mediumImpact();
    }

    await LocalAuthDb.toggleSave(user.id, widget.prompt.id);
    ref.read(currentUserProvider.notifier).refresh();
  }

  Color _modelColor(AiModel model) {
    switch (model) {
      case AiModel.gpt4: return const Color(0xFF10B981);
      case AiModel.gemini: return const Color(0xFF3B82F6);
      case AiModel.claude: return const Color(0xFFF59E0B);
      case AiModel.grok: return const Color(0xFF7C3AED);
      case AiModel.midjourney: return const Color(0xFFEC4899);
      default: return const Color(0xFF6B7280);
    }
  }

  Color _getAuthorColor(String name) {
    return HSLColor.fromAHSL(1.0, (name.hashCode % 360).toDouble(), 0.7, 0.4).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isLiked = user?.likedPromptIds.contains(widget.prompt.id) ?? false;
    final isSaved = user?.savedPromptIds.contains(widget.prompt.id) ?? false;
    
    final post = widget.prompt;
    final modelColor = _modelColor(post.aiModel);

    return Hero(
      tag: 'prompt_${post.id}',
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF13131F),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.07)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 24, offset: const Offset(0, 8)),
              BoxShadow(color: modelColor.withOpacity(0.08), blurRadius: 40, spreadRadius: -8),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                Container(
                  height: 2, width: double.infinity,
                  decoration: BoxDecoration(gradient: LinearGradient(colors: [modelColor, Colors.transparent])),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _buildAvatar(post),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(post.authorName, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                                Row(
                                  children: [
                                    _buildModelBadge(post, modelColor),
                                    const SizedBox(width: 8),
                                    Text(timeago.format(post.createdAt), style: GoogleFonts.inter(fontSize: 10, color: Colors.white38)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (post.isPremium) ...[
                             const Icon(Icons.stars_rounded, color: Colors.amber, size: 16),
                             const SizedBox(width: 4),
                             Text('${post.price.toInt()} BC', style: GoogleFonts.inter(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
                          ] else const Icon(Icons.more_horiz, color: Colors.white24, size: 20),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(post.title, style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white), maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(post.body, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF9999BB)), maxLines: 3, overflow: TextOverflow.ellipsis),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Wrap(
                          spacing: 6, runSpacing: 6,
                          children: [
                            ...post.tags.take(4).map((tag) => _buildTagChip(tag)),
                            if (post.tags.length > 4) _buildTagChip('+${post.tags.length - 4}', isMore: true),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Colors.white12),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildLikeButton(isLiked, post.likesCount + (isLiked ? 1 : 0)),
                          const SizedBox(width: 12),
                          _buildSaveButton(isSaved),
                          const SizedBox(width: 12),
                          const Icon(Icons.chat_bubble_outline_rounded, color: Colors.white38, size: 16),
                          const SizedBox(width: 4),
                          Text(post.commentsCount.formatK(), style: GoogleFonts.inter(fontSize: 12, color: Colors.white38)),
                          const Spacer(),
                          Text('${post.viewsCount.formatK()} views', style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF555570))),
                        ],
                      ),
                    ],
                  ),
                ),
                if (post.isAIPolished) Positioned(top: 12, right: 12, child: _buildAIBadge()),
                ..._particles.map((p) => _ParticleWidget(particle: p)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAIBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFFEC4899)])),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.auto_awesome, color: Colors.white, size: 10),
        const SizedBox(width: 2),
        Text('✨ AI', style: GoogleFonts.inter(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _buildAvatar(PromptPost post) {
     return CircleAvatar(
      radius: 18,
      backgroundColor: _getAuthorColor(post.authorName),
      backgroundImage: post.authorPhotoURL != null ? CachedNetworkImageProvider(post.authorPhotoURL!) : null,
      child: post.authorPhotoURL == null ? Text(post.authorName.substring(0, 1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)) : null,
    );
  }

  Widget _buildModelBadge(PromptPost post, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withOpacity(0.4))),
      child: Text(post.aiModel.name.toUpperCase(), style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
    );
  }

  Widget _buildTagChip(String tag, {bool isMore = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFF7C3AED).withOpacity(0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.25))),
      child: Text(isMore ? tag : '#$tag', style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF9988DD))),
    );
  }

  Widget _buildLikeButton(bool isLiked, int count) {
    return GestureDetector(
      onTap: _handleLike,
      child: Row(
        children: [
          ScaleTransition(
            scale: _likeScale,
            child: Icon(isLiked ? Icons.favorite : Icons.favorite_border, color: isLiked ? const Color(0xFFEC4899) : Colors.white38, size: 20),
          ),
          const SizedBox(width: 4),
          Text(count.formatK(), style: GoogleFonts.inter(fontSize: 12, color: isLiked ? const Color(0xFFEC4899) : Colors.white38)),
        ],
      ),
    );
  }

  Widget _buildSaveButton(bool isSaved) {
    return GestureDetector(
      onTap: _handleSave,
      child: ScaleTransition(
        scale: _saveScale,
        child: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border, color: isSaved ? const Color(0xFF7C3AED) : Colors.white38, size: 20),
      ),
    );
  }
}

class _Particle {
  final double angle;
  final DateTime startTime;
  _Particle({required this.angle, required this.startTime});
}

class _ParticleWidget extends StatefulWidget {
  final _Particle particle;
  const _ParticleWidget({required this.particle});
  @override
  State<_ParticleWidget> createState() => _ParticleWidgetState();
}

class _ParticleWidgetState extends State<_ParticleWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _distance;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _distance = Tween<double>(begin: 0, end: 40).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));
    _controller.forward();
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
        final x = math.cos(widget.particle.angle) * _distance.value;
        final y = math.sin(widget.particle.angle) * _distance.value;
        return Positioned(
          left: 40 + x, bottom: 16 + y,
          child: Opacity(opacity: _opacity.value, child: Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFEC4899), shape: BoxShape.circle))),
        );
      },
    );
  }
}
