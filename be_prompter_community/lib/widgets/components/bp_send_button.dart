import 'package:flutter/material.dart';

class BpSendButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool isLoading;

  const BpSendButton({
    super.key,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  State<BpSendButton> createState() => _BpSendButtonState();
}

class _BpSendButtonState extends State<BpSendButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _flyAnimation;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _flyAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(1.5, -1.5),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (widget.isLoading || _controller.isAnimating) return;
        
        await _controller.forward();
        setState(() => _isSuccess = true);
        
        await _controller.animateBack(0, curve: Curves.elasticOut, duration: const Duration(milliseconds: 200));
        
        widget.onTap();

        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          setState(() => _isSuccess = false);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: _isSuccess ? const Color(0xFF22C55E) : null,
          gradient: _isSuccess ? null : const LinearGradient(
            colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: widget.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final scale = 1.0 - _controller.value;
                    final offset = _flyAnimation.value;
                    
                    return Transform.translate(
                      offset: _isSuccess ? Offset.zero : Offset(offset.dx * 20, offset.dy * 20),
                      child: Transform.scale(
                        scale: _isSuccess ? (1.0 - _controller.value) : scale,
                        child: Icon(
                          _isSuccess ? Icons.check_rounded : Icons.send_rounded,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
