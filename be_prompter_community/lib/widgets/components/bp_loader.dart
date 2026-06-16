import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';

class BpLoader extends StatefulWidget {
  final bool isVisible;

  const BpLoader({super.key, required this.isVisible});

  @override
  State<BpLoader> createState() => _BpLoaderState();
}

class _BpLoaderState extends State<BpLoader> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _floatController;
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _floatController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !widget.isVisible,
      child: AnimatedOpacity(
        opacity: widget.isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          color: const Color(0xFF0D0D0D),
          child: Stack(
            children: [
              Center(
                child: AnimatedBuilder(
                  animation: _rotationController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _RingPainter(
                        rotation: _rotationController.value,
                      ),
                      size: const Size(200, 200),
                    );
                  },
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10), // Offset slightly for centering
                    AnimatedBuilder(
                      animation: _floatController,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, 10 * math.sin(_floatController.value * math.pi * 2)),
                          child: child,
                        );
                      },
                      child: Image.asset(
                        'assets/images/beprompter_robot.png',
                        width: 64,
                        height: 64,
                      ),
                    ),
                    const SizedBox(height: 120), // Push text below rings
                    Shimmer.fromColors(
                      baseColor: Colors.white,
                      highlightColor: const Color(0xFF7C3AED),
                      period: const Duration(seconds: 2),
                      child: Text(
                        'BePrompter',
                        style: GoogleFonts.syne(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double rotation;

  _RingPainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    // Ring 1 (outer, 80px radius): Color #7C3AED, rotation: 1x speed
    _drawRing(canvas, center, 80, const Color(0xFF7C3AED), rotation * 2 * math.pi);

    // Ring 2 (60px radius): Color #4F46E5, rotation: 1.5x speed (reverse)
    _drawRing(canvas, center, 60, const Color(0xFF4F46E5), -rotation * 1.5 * 2 * math.pi);

    // Ring 3 (40px radius): Color #EC4899, rotation: 2x speed
    _drawRing(canvas, center, 40, const Color(0xFFEC4899), rotation * 2 * 2 * math.pi);

    // Ring 4 (inner, 20px radius): Color white opacity 0.8, rotation: 3x speed
    _drawRing(canvas, center, 20, Colors.white.withOpacity(0.8), rotation * 3 * 2 * math.pi);
  }

  void _drawRing(Canvas canvas, Offset center, double radius, Color color, double angle) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, angle, math.pi * 1.5, false, paint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) => true;
}
