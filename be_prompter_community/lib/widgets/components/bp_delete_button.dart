import 'package:flutter/material.dart';

class BpDeleteButton extends StatefulWidget {
  final VoidCallback onConfirm;

  const BpDeleteButton({super.key, required this.onConfirm});

  @override
  State<BpDeleteButton> createState() => _BpDeleteButtonState();
}

class _BpDeleteButtonState extends State<BpDeleteButton> {
  bool _isExpanded = false;

  void _handleTap() {
    if (!_isExpanded) {
      setState(() => _isExpanded = true);
    } else {
      widget.onConfirm();
      _isExpanded = false; // Reset if needed, but usually parent removes it
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      onTapDown: (_) => setState(() => _isExpanded = true),
      onTapCancel: () => setState(() => _isExpanded = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: _isExpanded ? 120 : 44,
        height: 44,
        decoration: BoxDecoration(
          color: _isExpanded ? const Color(0xFFEF4444) : const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(_isExpanded ? 12 : 22),
          border: Border.all(
            color: const Color(0xFFEF4444).withOpacity(
0.4),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isExpanded ? Icons.close_rounded : Icons.delete_outline_rounded,
              color: _isExpanded ? Colors.white : const Color(0xFFEF4444),
              size: 20,
            ),
            if (_isExpanded) ...[
              const SizedBox(width: 8),
              const Text(
                'Delete?',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
