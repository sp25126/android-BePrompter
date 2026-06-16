import 'package:flutter/material.dart';

enum _DownloadState { idle, loading, done }

class BpDownloadButton extends StatefulWidget {
  final Future<void> Function() onDownload;

  const BpDownloadButton({super.key, required this.onDownload});

  @override
  State<BpDownloadButton> createState() => _BpDownloadButtonState();
}

class _BpDownloadButtonState extends State<BpDownloadButton> with SingleTickerProviderStateMixin {
  _DownloadState _state = _DownloadState.idle;
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  void _handleDownload() async {
    if (_state != _DownloadState.idle) return;

    setState(() => _state = _DownloadState.loading);
    _progressController.forward(from: 0.0);
    
    await widget.onDownload();
    
    if (mounted) {
      setState(() => _state = _DownloadState.done);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _state = _DownloadState.idle);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleDownload,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    switch (_state) {
      case _DownloadState.idle:
        return Container(
          key: const ValueKey('idle'),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF7C3AED), width: 1),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.download_rounded, color: Color(0xFF7C3AED), size: 18),
              SizedBox(width: 8),
              Text('Save Prompt', style: TextStyle(color: Colors.white, fontSize: 13)),
            ],
          ),
        );
      case _DownloadState.loading:
        return Container(
          key: const ValueKey('loading'),
          width: 140,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AnimatedBuilder(
              animation: _progressController,
              builder: (context, child) {
                return LinearProgressIndicator(
                  value: _progressController.value,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color?>(null),
                  // Customizing shader via theme/style works better for gradients
                );
              },
            ),
          ),
        );
      case _DownloadState.done:
        return Container(
          key: const ValueKey('done'),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF22C55E),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_rounded, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Saved!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
        );
    }
  }
}
