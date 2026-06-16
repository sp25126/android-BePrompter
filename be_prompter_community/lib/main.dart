import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'theme/app_theme.dart';
import 'theme/theme_interactions.dart';
import 'data/local_auth_db.dart';
import 'providers/auth_provider.dart';


// Screens
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/create_prompt_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/library_screen.dart';
import 'screens/prompt_detail_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/leaderboard_screen.dart';

// Components
import 'widgets/components/bp_menu_pill.dart';
import 'widgets/fluid_background.dart';
import 'widgets/components/speed_dial_menu.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive and set up local auth
  await LocalAuthDb.init();
  
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {}
  
  runApp(const ProviderScope(child: BePrompterApp()));
}

// ─── Router Provider ───
final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

final routerProvider = Provider<GoRouter>((ref) {
  // Simple trigger for router refresh on auth changes
  ref.watch(currentUserProvider);
  
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = LocalAuthDb.isLoggedIn;
      final loc = state.matchedLocation;
      
      final isAuthRoute = loc == '/login' || loc == '/register' || loc == '/splash';
      
      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }
      
      if (isLoggedIn && (loc == '/login' || loc == '/register')) {
        return '/feed';
      }
      
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainLayout(child: child),
        routes: [
          GoRoute(path: '/feed', pageBuilder: (context, state) => _buildTransition(const FeedScreen(), ref)),
          GoRoute(path: '/explore', pageBuilder: (context, state) => _buildTransition(const ExploreScreen(), ref)),
          GoRoute(path: '/create', pageBuilder: (context, state) => _buildTransition(const CreatePromptScreen(), ref)),
          GoRoute(path: '/profile', pageBuilder: (context, state) => _buildTransition(const ProfileScreen(), ref)),
          GoRoute(path: '/library', pageBuilder: (context, state) => _buildTransition(const LibraryScreen(), ref)),
          GoRoute(
            path: '/prompt/:id',
            pageBuilder: (context, state) {
              final id = state.pathParameters['id'];
              return _buildTransition(PromptDetailScreen(id: id), ref);
            },
          ),
          GoRoute(path: '/notifications', pageBuilder: (context, state) => _buildTransition(const NotificationsScreen(), ref)),
          GoRoute(path: '/leaderboard', pageBuilder: (context, state) => _buildTransition(const LeaderboardScreen(), ref)),
        ],
      ),
    ],
  );
});

class BePrompterApp extends ConsumerWidget {
  const BePrompterApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final theme = ref.watch(themeDataProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'BePrompter',
      routerConfig: router,
      theme: ThemeData(
        brightness: theme.background.computeLuminance() > 0.3 ? Brightness.light : Brightness.dark,
        scaffoldBackgroundColor: Colors.transparent,
        fontFamily: GoogleFonts.inter().fontFamily,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: theme.accent,
          brightness: theme.background.computeLuminance() > 0.3 ? Brightness.light : Brightness.dark,
          surface: theme.surface,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: theme.textPrimary,
          elevation: 0,
        ),
      ),
    );
  }
}

CustomTransitionPage<void> _buildTransition(Widget child, Ref ref) {
  final themeMode = ref.read(themeProvider);
  final interaction = ThemeInteraction.forTheme(themeMode);

  return CustomTransitionPage<void>(
    child: child,
    transitionDuration: interaction.pageTransitionDuration,
    reverseTransitionDuration: interaction.pageTransitionDuration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: interaction.pageTransitionCurve).animate(animation),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: interaction.pageTransitionCurve)),
          child: child,
        ),
      );
    },
  );
}

// ─── Theme Ripple Reveal Overlay ───
class ThemeRippleReveal extends StatefulWidget {
  final Widget child;
  const ThemeRippleReveal({super.key, required this.child});

  @override
  State<ThemeRippleReveal> createState() => _ThemeRippleRevealState();
}

class _ThemeRippleRevealState extends State<ThemeRippleReveal> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Offset _rippleCenter = const Offset(200, 400);
  Color _rippleColor = const Color(0xFF09091A);
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) setState(() => _isAnimating = false);
        _controller.reset();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void trigger(Offset center, Color color) {
    if (!mounted) return;
    setState(() {
      _rippleCenter = center;
      _rippleColor = color;
      _isAnimating = true;
    });
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final maxRadius = math.sqrt(size.width * size.width + size.height * size.height);

    return Stack(
      children: [
        widget.child,
        if (_isAnimating)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final progress = CurvedAnimation(
                    parent: _controller,
                    curve: Curves.easeOutQuart,
                  ).value;
                  final radius = progress * maxRadius;
                  final opacity = (1.0 - progress) * 0.7;

                  return CustomPaint(
                    painter: _RipplePainter(
                      center: _rippleCenter,
                      radius: radius,
                      color: _rippleColor.withOpacity(opacity),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _RipplePainter extends CustomPainter {
  final Offset center;
  final double radius;
  final Color color;

  _RipplePainter({required this.center, required this.radius, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _RipplePainter old) => old.radius != radius || old.color != color;
}

// ─── Main Layout ───
class MainLayout extends ConsumerStatefulWidget {
  final Widget child;
  const MainLayout({super.key, required this.child});

  @override
  ConsumerState<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends ConsumerState<MainLayout> {
  bool _isSpeedDialOpen = false;
  late final GlobalKey<_ThemeRippleRevealState> _rippleRevealKey;

  @override
  void initState() {
    super.initState();
    _rippleRevealKey = GlobalKey<_ThemeRippleRevealState>();
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();

    int currentIndex = 0;
    if (location.startsWith('/feed')) currentIndex = 0;
    else if (location.startsWith('/explore')) currentIndex = 1;
    else if (location.startsWith('/create')) currentIndex = 2;
    else if (location.startsWith('/library')) currentIndex = 3;
    else if (location.startsWith('/profile')) currentIndex = 4;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ThemeRippleReveal(
        key: _rippleRevealKey,
        child: Stack(
          children: [
            const Positioned.fill(child: FluidBackground()),
            Positioned.fill(child: widget.child),
            Positioned.fill(
              child: SpeedDialMenu(
                isOpen: _isSpeedDialOpen,
                onClose: () => setState(() => _isSpeedDialOpen = false),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 28,
              child: Center(
                child: BpMenuPill(
                  currentIndex: currentIndex,
                  onTap: (index) {
                    if (index == 2) {
                      setState(() => _isSpeedDialOpen = !_isSpeedDialOpen);
                      return;
                    }
                    setState(() => _isSpeedDialOpen = false);
                    switch (index) {
                      case 0: context.go('/feed'); break;
                      case 1: context.go('/explore'); break;
                      case 3: context.go('/library'); break;
                      case 4: context.go('/profile'); break;
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
