import 'dart:math' as math;
import 'package:flutter/material.dart';

class BeCoinWidget extends StatefulWidget {
  final double size;
  final int? count;

  const BeCoinWidget({
    super.key,
    this.size = 32,
    this.count,
  });

  @override
  State<BeCoinWidget> createState() => _BeCoinWidgetState();
}

class _BeCoinWidgetState extends State<BeCoinWidget> with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _rotationController,
          builder: (context, child) {
            final angle = _rotationController.value * 2 * math.pi;
            return Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.002)
                ..rotateY(angle),
              alignment: Alignment.center,
              child: child,
            );
          },
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFF59E0B),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF59E0B).withOpacity(0.3),
                  blurRadius: 10,
                )
              ],
            ),
            child: Stack(
              children: [
                ClipOval(
                  child: Image.asset(
                    'assets/images/beprompter_robot.png',
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  bottom: widget.size * 0.1,
                  right: widget.size * 0.1,
                  child: Text(
                    'B',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: widget.size * 0.35,
                      shadows: const [Shadow(blurRadius: 4, color: Colors.black)],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.count != null) ...[
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Be Coins',
                style: TextStyle(color: Colors.white38, fontSize: 11),
              ),
              Text(
                '${widget.count}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
