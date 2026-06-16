import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/fluid_background.dart';
import '../widgets/components/tap_feedback.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _logoController;
  int _currentPage = 0;
  bool _isOnboarded = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _checkOnboardingState();
  }

  Future<void> _checkOnboardingState() async {
    final prefs = await SharedPreferences.getInstance();
    _isOnboarded = prefs.getBool('onboarded') ?? false;

    if (_isOnboarded) {
      _logoController.forward().then((_) {
        context.go('/login');
      });
    } else {
      _logoController.forward();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  final List<OnboardingData> _onboardingPages = [
    OnboardingData(
      icon: Icons.auto_awesome,
      color: const Color(0xFF7C3AED),
      title: 'The AI Prompt Community',
      subtitle: 'Discover prompts that actually work from people who use AI daily.',
    ),
    OnboardingData(
      icon: Icons.people_alt_rounded,
      color: const Color(0xFFEC4899),
      title: 'Learn From The Best',
      subtitle: 'Follow top prompt engineers and save their best work to your library.',
    ),
    OnboardingData(
      icon: Icons.rocket_launch_rounded,
      color: const Color(0xFF7C3AED), // Will apply gradient in widget
      title: 'Create & Share',
      subtitle: 'Publish your own prompts. Earn Be Coins. Build your reputation.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (_isOnboarded) {
      return _buildStaticSplash();
    }

    return Scaffold(
      body: Stack(
        children: [
          const FluidBackground(),
          PageView.builder(
            controller: _pageController,
            itemCount: _onboardingPages.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              return _OnboardingPageView(data: _onboardingPages[index], index: index);
            },
          ),
          _buildNavigationOverlay(),
        ],
      ),
    );
  }

  Widget _buildStaticSplash() {
    return Scaffold(
      body: Stack(
        children: [
          const FluidBackground(),
          Center(
            child: ScaleTransition(
              scale: CurvedAnimation(
                parent: _logoController,
                curve: Curves.elasticOut,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/Bepro.jpg', width: 120),
                  const SizedBox(height: 16),
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
                    ).createShader(bounds),
                    child: Text(
                      'BePrompter',
                      style: GoogleFonts.syne(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationOverlay() {
    return Positioned(
      bottom: 60,
      left: 20,
      right: 20,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _onboardingPages.length,
              (index) => _DotIndicator(isActive: _currentPage == index),
            ),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => _completeOnboarding(),
                child: Text(
                  'Skip',
                  style: GoogleFonts.inter(color: Colors.white38),
                ),
              ),
              TapFeedback(
                onTap: () {
                  if (_currentPage == _onboardingPages.length - 1) {
                    _completeOnboarding();
                  } else {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOutCubic,
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _currentPage == 2
                          ? [const Color(0xFF7C3AED), const Color(0xFFEC4899)]
                          : [const Color(0xFF7C3AED), const Color(0xFF4F46E5)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    _currentPage == 2 ? 'Get Started' : 'Next',
                    style: GoogleFonts.syne(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarded', true);
    if (mounted) context.go('/login');
  }
}

class _OnboardingPageView extends StatelessWidget {
  final OnboardingData data;
  final int index;

  const _OnboardingPageView({required this.data, required this.index});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: data.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(60),
              border: Border.all(color: data.color.withOpacity(0.2)),
            ),
            child: Icon(
              data.icon,
              size: 100,
              color: data.color,
            ),
          ),
          const SizedBox(height: 60),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.syne(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            data.subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 15,
              color: Colors.white54,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _DotIndicator extends StatelessWidget {
  final bool isActive;
  const _DotIndicator({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: isActive ? 20 : 6,
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF7C3AED) : Colors.white24,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class OnboardingData {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  OnboardingData({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });
}
