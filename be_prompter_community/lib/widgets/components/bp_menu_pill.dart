import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';

class BpMenuPill extends ConsumerWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BpMenuPill({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeDataProvider);

    return Container(
      height: 64,
      width: MediaQuery.of(context).size.width * 0.88,
      decoration: BoxDecoration(
        color: theme.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: theme.accent.withOpacity(0.25), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: theme.accentGlow.withOpacity(0.22),
            blurRadius: 30,
            spreadRadius: -5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _NavItem(index: 0, icon: Icons.feed_rounded, label: 'Feed', currentIndex: currentIndex, onTap: onTap),
          _NavItem(index: 1, icon: Icons.explore_rounded, label: 'Explore', currentIndex: currentIndex, onTap: onTap),
          _CreateButton(onTap: () => onTap(2), theme: theme),
          _NavItem(index: 3, icon: Icons.bookmark_rounded, label: 'Library', currentIndex: currentIndex, onTap: onTap),
          _NavItem(index: 4, icon: Icons.person_rounded, label: 'Profile', currentIndex: currentIndex, onTap: onTap),
        ],
      ),
    );
  }
}

class _NavItem extends ConsumerWidget {
  final int index, currentIndex;
  final IconData icon;
  final String label;
  final Function(int) onTap;

  const _NavItem({
    required this.index,
    required this.currentIndex,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeDataProvider);
    final isActive = currentIndex == index;

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(horizontal: isActive ? 14 : 10, vertical: 8),
        decoration: isActive
            ? BoxDecoration(
                gradient: LinearGradient(colors: theme.gradientPrimary),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: theme.accent.withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              )
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? Colors.white : theme.textSecondary.withOpacity(0.4), size: 22),
            if (isActive) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CreateButton extends StatelessWidget {
  final VoidCallback onTap;
  final AppThemeData theme;

  const _CreateButton({required this.onTap, required this.theme});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: theme.gradientSecondary),
          boxShadow: [
            BoxShadow(
              color: theme.accentSecondary.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}
