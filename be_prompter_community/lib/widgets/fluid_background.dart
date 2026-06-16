import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';

class FluidBackground extends ConsumerStatefulWidget {
  final double turbulence;
  const FluidBackground({super.key, this.turbulence = 0.0});

  @override
  ConsumerState<FluidBackground> createState() => _FluidBackgroundState();
}

class _FluidBackgroundState extends ConsumerState<FluidBackground> with TickerProviderStateMixin {
  late AnimationController _ctrl1;
  late AnimationController _ctrl2;
  late AnimationController _ctrl3;

  @override
  void initState() {
    super.initState();
    _ctrl1 = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
    _ctrl2 = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();
    _ctrl3 = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl1.dispose();
    _ctrl2.dispose();
    _ctrl3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final theme = ref.watch(themeDataProvider);

    return RepaintBoundary(
      child: Stack(
        children: [
          // Background fill color
          Positioned.fill(child: ColoredBox(color: theme.background)),

          // Animated blobs
          Positioned.fill(
            child: AnimatedBuilder(
              animation: Listenable.merge([_ctrl1, _ctrl2, _ctrl3]),
              builder: (context, _) {
                return CustomPaint(
                  painter: _BlobPainter(
                    t1: _ctrl1.value,
                    t2: _ctrl2.value,
                    t3: _ctrl3.value,
                    turbulence: widget.turbulence,
                    themeMode: themeMode,
                    theme: theme,
                  ),
                );
              },
            ),
          ),

          // Static dot-grid texture
          const Positioned.fill(
            child: CustomPaint(painter: DotGridPainter()),
          ),

          // bePrompterOfficial: floor glow at bottom 40%
          if (themeMode == AppThemeMode.bePrompterOfficial)
            Positioned.fill(
              child: IgnorePointer(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.4,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          const Color(0xFF7C3AED).withOpacity(0.04),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // nordIce: frost vignette around edges
          if (themeMode == AppThemeMode.nordIce)
            const Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _FrostVignettePainter())),
            ),
        ],
      ),
    );
  }
}

class _BlobPainter extends CustomPainter {
  final double t1, t2, t3, turbulence;
  final AppThemeMode themeMode;
  final AppThemeData theme;

  _BlobPainter({
    required this.t1,
    required this.t2,
    required this.t3,
    required this.turbulence,
    required this.themeMode,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final turbMult = 1 + turbulence * 3;

    if (themeMode == AppThemeMode.bePrompterOfficial) {
      // Official: 3 blob system — clockwise / counter-clockwise orbits
      // Blob 1: Violet, orbits clockwise 12s
      final angle1 = t1 * math.pi * 2;
      _drawBlob(canvas, size,
        const Color(0xFF7C3AED).withOpacity(0.18),
        Offset(w * 0.5 + math.cos(angle1) * w * 0.25, h * 0.45 + math.sin(angle1) * h * 0.15),
        220,
      );
      // Blob 2: Magenta, orbits counter-clockwise 18s
      final angle2 = -t2 * math.pi * 2;
      _drawBlob(canvas, size,
        const Color(0xFFD946EF).withOpacity(0.10),
        Offset(w * 0.5 + math.cos(angle2) * w * 0.30, h * 0.55 + math.sin(angle2) * h * 0.20),
        180,
      );
      // Blob 3: Indigo, slow left-right drift 20s
      _drawBlob(canvas, size,
        const Color(0xFF4F46E5).withOpacity(0.12),
        Offset(w * 0.5 + math.sin(t3 * math.pi) * w * 0.35, h * 0.35),
        260,
      );
    } else {
      // All other themes: organic 3-blob layout
      _drawBlob(canvas, size,
        theme.accent.withOpacity(0.40),
        Offset(w * 0.5 + math.sin(t1 * math.pi * 2) * 50 * turbMult, h * 0.8 - t1 * h * 0.4),
        w * 0.8 + math.sin(t1 * math.pi) * 100 * turbMult,
      );
      _drawBlob(canvas, size,
        theme.accentTertiary.withOpacity(0.25),
        Offset(w * 0.8 + math.cos(t2 * math.pi) * 30 * turbMult, h * 0.2 + math.sin(t2 * math.pi * 2) * 40 * turbMult),
        w * 0.6 + math.sin(t2 * math.pi) * 80 * turbMult,
      );
      _drawBlob(canvas, size,
        theme.accentSecondary.withOpacity(0.18),
        Offset(w * 0.2 + math.sin(t3 * math.pi) * 100 * turbMult, h * 0.7 + math.cos(t3 * math.pi * 0.5) * 60 * turbMult),
        w * 0.7 + math.sin(t3 * math.pi * 2) * 50 * turbMult,
      );
    }
  }

  void _drawBlob(Canvas canvas, Size size, Color color, Offset center, double radius) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _BlobPainter oldDelegate) => true;
}

class DotGridPainter extends CustomPainter {
  const DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.015)
      ..style = PaintingStyle.fill;

    const double spacing = 14.0;
    const double radius = 1.0;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(DotGridPainter oldDelegate) => false;
}

class _FrostVignettePainter extends CustomPainter {
  const _FrostVignettePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.9,
        colors: [
          Colors.transparent,
          Colors.white.withOpacity(0.04),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant _FrostVignettePainter oldDelegate) => false;
}
