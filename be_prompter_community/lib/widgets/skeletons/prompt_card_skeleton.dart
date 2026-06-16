import 'package:flutter/material.dart';
import '../components/shimmer_box.dart';

class PromptCardSkeleton extends StatelessWidget {
  const PromptCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.transparent, // Let shimmer show through
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ShimmerBox(width: 40, height: 40, borderRadius: 20),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 120, height: 16),
                  SizedBox(height: 4),
                  ShimmerBox(width: 60, height: 12),
                ],
              ),
              Spacer(),
              ShimmerBox(width: 24, height: 24, borderRadius: 12),
            ],
          ),
          SizedBox(height: 24),
          ShimmerBox(width: double.infinity, height: 24),
          SizedBox(height: 12),
          ShimmerBox(width: double.infinity, height: 16),
          SizedBox(height: 8),
          ShimmerBox(width: 250, height: 16),
          SizedBox(height: 8),
          ShimmerBox(width: 180, height: 16),
          SizedBox(height: 32),
          Row(
            children: [
              ShimmerBox(width: 60, height: 24, borderRadius: 8),
              SizedBox(width: 8),
              ShimmerBox(width: 80, height: 24, borderRadius: 8),
              SizedBox(width: 8),
              ShimmerBox(width: 50, height: 24, borderRadius: 8),
              Spacer(),
              ShimmerBox(width: 40, height: 24, borderRadius: 12),
            ],
          ),
        ],
      ),
    );
  }
}
