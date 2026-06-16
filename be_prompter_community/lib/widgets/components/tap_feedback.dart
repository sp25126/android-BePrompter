import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../theme/theme_interactions.dart';

/// A tap-feedback wrapper that respects each theme's unique interaction language.
/// Scale, duration, curve, and haptics are all driven by ThemeInteraction.forTheme().
class TapFeedback extends ConsumerStatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double? scaleTo; // Override if desired; otherwise uses theme's scale

  const TapFeedback({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scaleTo,
  });

  @override
  ConsumerState<TapFeedback> createState() => _TapFeedbackState();
}

class _TapFeedbackState extends ConsumerState<TapFeedback> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  ThemeInteraction? _interaction;

  @override
  void initState() {
    super.initState();
    // Use read for initial values to avoid immediate rebuild loops
    _interaction = ThemeInteraction.forTheme(ref.read(themeProvider));
    _initAnimation(_interaction!);
  }

  void _initAnimation(ThemeInteraction interaction) {
    _controller = AnimationController(
      vsync: this,
      duration: interaction.tapDuration,
      reverseDuration: interaction.tapReverseDuration,
    );
    _updateScaleAnimation(interaction);
  }

  void _updateScaleAnimation(ThemeInteraction interaction) {
    final targetScale = widget.scaleTo ?? interaction.tapScale;
    _scaleAnimation = Tween<double>(begin: 1.0, end: targetScale).animate(
      CurvedAnimation(parent: _controller, curve: interaction.tapCurve),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    if (widget.onTap != null && mounted) {
      _controller.forward();
    }
  }

  void _handleTapUp(TapUpDetails _) {
    if (widget.onTap != null && mounted) {
      _controller.reverse();
    }
  }

  void _handleTapCancel() {
    if (widget.onTap != null && mounted) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to theme changes and update controller parameters without recreating it
    // Using watch here is correct for reactivity, but we must be careful with state side-effects
    final themeMode = ref.watch(themeProvider);
    final interaction = ThemeInteraction.forTheme(themeMode);

    if (_interaction != interaction) {
      // Update existing controller instead of recreating it to avoid Ticker issues
      _interaction = interaction;
      _controller.duration = interaction.tapDuration;
      _controller.reverseDuration = interaction.tapReverseDuration;
      _updateScaleAnimation(interaction);
    }

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onLongPress: widget.onLongPress,
      onTap: widget.onTap == null ? null : () {
        if (mounted) {
          interaction.hapticTap();
          widget.onTap!();
        }
      },
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}
