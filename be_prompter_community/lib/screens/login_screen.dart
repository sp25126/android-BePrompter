import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../widgets/fluid_background.dart';
import '../data/local_auth_db.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

enum _BorderState { idle, emailActive, emailTyping, passwordActive, passwordTyping, success, error }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with TickerProviderStateMixin {
  // Mode State
  bool _isRegisterMode = false;
  
  // Controllers
  final _identifierController = TextEditingController(); // login email/username
  final _displayNameController = TextEditingController(); // register
  final _usernameController = TextEditingController(); // register
  final _emailController = TextEditingController(); // register
  final _passwordController = TextEditingController(); // both
  final _confirmPasswordController = TextEditingController(); // register

  final _identifierFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _displayNameFocus = FocusNode();
  final _usernameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  // Animation controllers
  late AnimationController _cardEntryController;
  late AnimationController _borderController;
  late AnimationController _tiltController;
  late AnimationController _shakeController;
  late AnimationController _flipController;
  late AnimationController _bgTurbController;
  late AnimationController _typingPulseController;
  late AnimationController _modeSlideController;

  late VideoPlayerController _robotVideoController;

  // State
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;
  Offset _tiltOffset = Offset.zero;
  bool _showBackFace = false;
  double _turbulence = 0.0;
  bool _videoReady = false;

  _BorderState _borderState = _BorderState.idle;

  @override
  void initState() {
    super.initState();

    _cardEntryController = AnimationController(
        duration: const Duration(milliseconds: 700), vsync: this);

    _borderController = AnimationController(
        duration: const Duration(seconds: 3), vsync: this)..repeat();

    _tiltController = AnimationController(
        duration: const Duration(milliseconds: 400), vsync: this);

    _shakeController = AnimationController(
        duration: const Duration(milliseconds: 500), vsync: this);

    _flipController = AnimationController(
      duration: const Duration(milliseconds: 600), vsync: this,
    );

    _bgTurbController = AnimationController(
        duration: const Duration(milliseconds: 1000), vsync: this);

    // CRITICAL: flip listener — must be added here, not elsewhere
    _flipController.addListener(() {
      if (_flipController.value >= 0.5 && !_showBackFace) {
        setState(() => _showBackFace = true);
        // Start robot video when back face appears
        if (_robotVideoController.value.isInitialized) {
          _robotVideoController.play();
        }
      }
    });

    // Card entrance
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _cardEntryController.forward();
    });

    _typingPulseController = AnimationController(
        duration: const Duration(milliseconds: 300), vsync: this);

    _modeSlideController = AnimationController(
        duration: const Duration(milliseconds: 400), vsync: this);

    _bgTurbController.addListener(() {
      setState(() => _turbulence = _bgTurbController.value);
    });

    // ── FOCUS LISTENERS ──
    void onFocus(FocusNode node, _BorderState state, double turb) {
      if (node.hasFocus) {
        setState(() => _borderState = state);
        _bgTurbController.animateTo(turb, curve: Curves.easeOut);
      } else if (![_identifierFocus, _passwordFocus, _displayNameFocus, _usernameFocus, _emailFocus, _confirmPasswordFocus].any((f) => f.hasFocus)) {
        setState(() => _borderState = _BorderState.idle);
        _bgTurbController.animateTo(0.0, curve: Curves.easeOut);
      }
    }

    _identifierFocus.addListener(() => onFocus(_identifierFocus, _BorderState.emailActive, 0.3));
    _displayNameFocus.addListener(() => onFocus(_displayNameFocus, _BorderState.emailActive, 0.3));
    _usernameFocus.addListener(() => onFocus(_usernameFocus, _BorderState.emailActive, 0.3));
    _emailFocus.addListener(() => onFocus(_emailFocus, _BorderState.emailActive, 0.3));
    _passwordFocus.addListener(() => onFocus(_passwordFocus, _BorderState.passwordActive, 0.65));
    _confirmPasswordFocus.addListener(() => onFocus(_confirmPasswordFocus, _BorderState.passwordActive, 0.65));

    // ── TYPING LISTENERS ──
    void onType(TextEditingController ctrl, FocusNode node, _BorderState activeState, _BorderState typingState) {
      if (node.hasFocus && ctrl.text.isNotEmpty) {
        if (_borderState != typingState) setState(() => _borderState = typingState);
        _typingPulseController.forward(from: 0.0);
      }
    }

    _identifierController.addListener(() => onType(_identifierController, _identifierFocus, _BorderState.emailActive, _BorderState.emailTyping));
    _passwordController.addListener(() => onType(_passwordController, _passwordFocus, _BorderState.passwordActive, _BorderState.passwordTyping));

    _robotVideoController = VideoPlayerController.asset(
      'assets/videos/robot.prompt.mp4',
    )..initialize().then((_) {
      if (mounted) {
        setState(() => _videoReady = true);
        _robotVideoController.setLooping(true);
        _robotVideoController.setVolume(0.0);
      }
    });
  }

  @override
  void dispose() {
    _cardEntryController.dispose();
    _borderController.dispose();
    _tiltController.dispose();
    _shakeController.dispose();
    _flipController.dispose();
    _bgTurbController.dispose();
    _typingPulseController.dispose();
    _modeSlideController.dispose();
    _robotVideoController.dispose();
    _identifierController.dispose();
    _displayNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _identifierFocus.dispose();
    _passwordFocus.dispose();
    _displayNameFocus.dispose();
    _usernameFocus.dispose();
    _emailFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isRegisterMode = !_isRegisterMode;
      _errorMessage = null;
    });
    HapticFeedback.selectionClick();
    if (_isRegisterMode) {
      _modeSlideController.forward();
    } else {
      _modeSlideController.reverse();
    }
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();
    
    if (_isRegisterMode) {
      await _handleRegister();
    } else {
      await _handleLogin();
    }
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;
    
    if (identifier.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Please fill in both fields.');
      _triggerError('Please fill in both fields.');
      return;
    }

    setState(() { _isLoading = true; _errorMessage = null; });
    
    // Small UX delay so loading spinner is visible
    await Future.delayed(const Duration(milliseconds: 800));
    
    if (!mounted) return; // CRITICAL guard after await
    
    final result = await LocalAuthDb.login(
      identifier: identifier, password: password);
    
    if (!mounted) return; // CRITICAL guard after await
    
    if (result.isSuccess) {
      ref.read(currentUserProvider.notifier).refresh();
      _triggerSuccess();
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = result.error ?? 'Login failed. Try again.';
      });
      _triggerError(result.error ?? 'Login failed. Try again.');
    }
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();
    
    if (_displayNameController.text.trim().isEmpty ||
        _usernameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      setState(() => _errorMessage = 'Please fill in all fields.');
      _triggerError('Please fill in all fields.');
      return;
    }
    
    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() => _errorMessage = 'Passwords do not match.');
      _triggerError('Passwords do not match.');
      return;
    }

    setState(() { _isLoading = true; _errorMessage = null; });
    
    await Future.delayed(const Duration(milliseconds: 1000));
    
    if (!mounted) return;
    
    final result = await LocalAuthDb.register(
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      displayName: _displayNameController.text.trim(),
      password: _passwordController.text,
    );
    
    if (!mounted) return;
    
    if (result.isSuccess) {
      ref.read(currentUserProvider.notifier).refresh();
      _triggerSuccess();
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = result.error ?? 'Registration failed.';
      });
      _triggerError(result.error ?? 'Registration failed.');
    }
  }

  void _triggerSuccess() {
    if (!mounted) return;
    
    setState(() {
      _isLoading = false;
      _borderState = _BorderState.success;
      _showBackFace = false; // reset before flip starts
    });
    
    HapticFeedback.lightImpact();
    
    // Small delay so green border is visible first
    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _flipController.forward(from: 0.0);
    });
    
    // Navigate after flip completes + hold (600ms flip + 800ms hold)
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      context.go('/feed');
    });
  }

  void _triggerError(String message) {
    setState(() {
      _isLoading = false;
      _borderState = _BorderState.error;
      _errorMessage = message;
    });
    HapticFeedback.heavyImpact();
    if (mounted) _shakeController.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _borderState = _BorderState.idle);
    });
  }

  List<Color> get _borderColors {
    switch (_borderState) {
      case _BorderState.idle:
        return [const Color(0xFF7C3AED).withOpacity(0.4), const Color(0xFF4F46E5).withOpacity(0.3), const Color(0xFF7C3AED).withOpacity(0.4)];
      case _BorderState.emailActive:
        return [const Color(0xFF7C3AED), const Color(0xFF4F46E5), const Color(0xFF818CF8), const Color(0xFF7C3AED)];
      case _BorderState.emailTyping:
        return [const Color(0xFF00FFFF), const Color(0xFF0EA5E9), const Color(0xFF00FFFF)];
      case _BorderState.passwordActive:
      case _BorderState.passwordTyping:
        return [const Color(0xFFEAB308), const Color(0xFF22C55E), const Color(0xFF86EFAC), const Color(0xFFEAB308)];
      case _BorderState.success:
        return [const Color(0xFF22C55E), const Color(0xFFFFFFFF), const Color(0xFF86EFAC), const Color(0xFF22C55E)];
      case _BorderState.error:
        return [const Color(0xFFEF4444), const Color(0xFFFCA5A5), const Color(0xFFEF4444)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);
    
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      resizeToAvoidBottomInset: true,
      body: Stack(children: [
        Positioned.fill(child: FluidBackground(turbulence: _turbulence)),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _cardEntryController,
                  _shakeController,
                  _flipController,
                ]),
                builder: (context, child) {
                  final entryValue = CurvedAnimation(
                    parent: _cardEntryController,
                    curve: Curves.easeOutCubic,
                  ).value;
                  
                  final shakeOffset = _shakeController.isAnimating
                    ? _buildShakeTween().evaluate(_shakeController)
                    : 0.0;
                  
                  final flipAngle = _flipController.value * math.pi;
                  
                  return Transform.translate(
                    offset: Offset(shakeOffset, (1 - entryValue) * 60),
                    child: Opacity(
                      opacity: entryValue.clamp(0.0, 1.0),
                      child: Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(flipAngle),
                        alignment: Alignment.center,
                        child: _showBackFace
                          ? _buildBackFace()
                          : _buildFrontCard(theme),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildFrontCard(AppThemeData theme) {
    return GestureDetector(
      onPanUpdate: (details) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null) setState(() => _tiltOffset = details.localPosition - box.size.center(Offset.zero));
      },
      onPanEnd: (_) {
        _tiltController.forward(from: 0.0);
        final spring = Tween<Offset>(begin: _tiltOffset, end: Offset.zero).animate(CurvedAnimation(parent: _tiltController, curve: Curves.elasticOut));
        spring.addListener(() => setState(() => _tiltOffset = spring.value));
      },
      child: AnimatedBuilder(
        animation: Listenable.merge([_borderController, _typingPulseController]),
        builder: (context, child) {
          final pulse = Curves.easeOut.transform(_typingPulseController.value);
          final currentGlow = (_borderState == _BorderState.idle ? 8.0 : 20.0) + (pulse * 15.0);
          
          return CustomPaint(
            painter: _SpinningBorderPainter(
              colors: _borderColors,
              sweepAngle: _borderController.value * 2 * math.pi,
              glowRadius: currentGlow,
              borderRadius: 28,
              strokeWidth: 2.0 + (pulse * 1.5),
            ),
            child: Container(
              width: MediaQuery.of(context).size.width * 0.88,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(color: const Color(0xFF12122A), borderRadius: BorderRadius.circular(26)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   // Logo
                  _buildLogo(),
                  const SizedBox(height: 12),
                  Text('BePrompter', style: GoogleFonts.syne(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                  Text(_isRegisterMode ? 'Join the movement' : 'The AI Prompt Community', 
                    style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF8888AA))),
                  const SizedBox(height: 24),
                  
                  // Mode Toggle
                  _buildModeToggle(),
                  const SizedBox(height: 24),

                  // Form Content
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: Column(
                      children: [
                        if (!_isRegisterMode) ...[
                          _buildTextField(
                            controller: _identifierController,
                            focusNode: _identifierFocus,
                            label: 'Email or Username',
                            hintText: 'Enter your email or @username',
                            prefix: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: _identifierController.text.contains('@') 
                                ? Icon(Icons.email_outlined, key: const ValueKey('email'), color: theme.accent, size: 20)
                                : Icon(Icons.alternate_email, key: const ValueKey('at'), color: theme.accent, size: 20),
                            ),
                          ),
                        ] else ...[
                          _buildTextField(
                            controller: _displayNameController,
                            focusNode: _displayNameFocus,
                            label: 'Display Name',
                            hintText: 'How you appear to others',
                            prefix: Icon(Icons.badge_outlined, color: theme.accent, size: 20),
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _usernameController,
                            focusNode: _usernameFocus,
                            label: 'Username',
                            hintText: '@handle',
                            prefix: Padding(
                              padding: const EdgeInsets.only(top: 14, left: 16),
                              child: Text('@', style: GoogleFonts.syne(color: theme.accent, fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _emailController,
                            focusNode: _emailFocus,
                            label: 'Email Address',
                            hintText: 'your@email.com',
                            prefix: Icon(Icons.email_outlined, color: theme.accent, size: 20),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _passwordController,
                          focusNode: _passwordFocus,
                          label: 'Password',
                          hintText: '••••••••',
                          obscureText: _obscurePassword,
                          prefix: Icon(Icons.lock_outline, color: theme.accent, size: 20),
                          suffix: IconButton(
                            icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: theme.accent, size: 20),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        if (_isRegisterMode) ...[
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _confirmPasswordController,
                            focusNode: _confirmPasswordFocus,
                            label: 'Confirm Password',
                            hintText: '••••••••',
                            obscureText: _obscurePassword,
                            prefix: Icon(Icons.lock_outline, color: theme.accent, size: 20),
                            suffix: _confirmPasswordController.text.isEmpty ? null : Icon(
                              _passwordController.text == _confirmPasswordController.text ? Icons.check_circle_rounded : Icons.error_rounded,
                              color: _passwordController.text == _confirmPasswordController.text ? Colors.green : Colors.red,
                              size: 18,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  if (!_isRegisterMode) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => _showForgotPassword(),
                        child: Text('Forgot Password?', style: TextStyle(color: theme.accent, fontSize: 12)),
                      ),
                    ),
                  ] else const SizedBox(height: 24),

                  // Error Message
                  if (_errorMessage != null) ...[
                     Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.red.withOpacity(0.3))),
                      child: Row(children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 16),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red, fontSize: 12))),
                      ]),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Submit Button
                  _buildSubmitButton(theme),
                  const SizedBox(height: 20),
                  
                   // Mode Switcher Link
                  GestureDetector(
                    onTap: _toggleMode,
                    child: RichText(
                      text: TextSpan(
                        text: _isRegisterMode ? 'Already have an account? ' : 'New here? ',
                        style: const TextStyle(color: Colors.white38, fontSize: 13),
                        children: [
                          TextSpan(
                            text: _isRegisterMode ? 'Sign In' : 'Create Account',
                            style: TextStyle(color: theme.accent, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogo() {
     return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: (_borderState == _BorderState.emailTyping || _borderState == _BorderState.passwordTyping)
        ? Container(
            key: const ValueKey('typing'), width: 56, height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              image: const DecorationImage(image: AssetImage('assets/Bepro.jpg'), fit: BoxFit.cover),
              boxShadow: [BoxShadow(color: (_borderState == _BorderState.emailTyping ? Colors.cyan : Colors.green).withOpacity(0.3), blurRadius: 10)]
            ),
          )
        : Container(
            key: const ValueKey('default'), width: 56, height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 30),
          ),
    );
  }

  Widget _buildModeToggle() {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white10)),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            alignment: _isRegisterMode ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: (MediaQuery.of(context).size.width * 0.88 - 64) / 2,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)]),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [BoxShadow(color: const Color(0xFF7C3AED).withOpacity(0.3), blurRadius: 8)],
              ),
            ),
          ),
          Row(
            children: [
              _buildToggleItem('Sign In', !_isRegisterMode),
              _buildToggleItem('Register', _isRegisterMode),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem(String title, bool active) {
    return Expanded(
      child: GestureDetector(
        onTap: () { if (!active) _toggleMode(); },
        child: Center(
          child: Text(title, style: TextStyle(color: active ? Colors.white : Colors.white38, fontWeight: active ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required String hintText,
    Widget? prefix,
    Widget? suffix,
    bool obscureText = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF8888AA))),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          focusNode: focusNode,
          obscureText: obscureText,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Color(0xFF44446A), fontSize: 14),
            filled: true,
            fillColor: const Color(0xFF0A0A1A),
            prefixIcon: prefix,
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF2A2A4A))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF2A2A4A))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF7C3AED))),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(AppThemeData theme) {
    return GestureDetector(
      onTap: _isLoading ? null : _handleSubmit,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)]),
          boxShadow: [BoxShadow(color: const Color(0xFF7C3AED).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Center(
          child: _isLoading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(_isRegisterMode ? 'Create Account' : 'Sign In', style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildBackFace() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      // Mirror for flip
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()..rotateY(math.pi),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            
            // ── ROBOT + TITLE ROW ──
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                
                // Robot video
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: _videoReady
                      ? FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: _robotVideoController.value.size.width,
                            height: _robotVideoController.value.size.height,
                            child: VideoPlayer(_robotVideoController),
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Center(
                            child: Icon(Icons.smart_toy_rounded,
                              color: Colors.white, size: 38),
                          ),
                        ),
                  ),
                ),
                
                const SizedBox(width: 14),
                
                // BePrompter text
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('BePrompter',
                      style: GoogleFonts.syne(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.5)),
                    const SizedBox(height: 3),
                    Text(_isRegisterMode
                      ? 'Account created! ✨'
                      : 'Welcome back! ✨',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.8))),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Divider
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  Colors.transparent,
                  Colors.white.withOpacity(0.3),
                  Colors.transparent,
                ]),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Success text
            Text(
              _isRegisterMode
                ? '🎉 Ready to explore!'
                : '🚀 Taking you in...',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w500)),
            
            const SizedBox(height: 16),
            
            // Loading indicator
            SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(
                color: Colors.white.withOpacity(0.7),
                strokeWidth: 2.0),
            ),
          ],
        ),
      ),
    );
  }

  void _showForgotPassword() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(32),
        decoration: const BoxDecoration(color: Color(0xFF1A1A2E), borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            const Icon(Icons.lock_reset_rounded, color: Color(0xFF7C3AED), size: 48),
            const SizedBox(height: 16),
            Text('Forgot Password?', style: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            const Text(
              'Password recovery is not available in offline mode. If you forgot your password, please create a new account.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('I Understand'),
            ),
          ],
        ),
      ),
    );
  }

  TweenSequence<double> _buildShakeTween() {
    return TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -14.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -14.0, end: 14.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 14.0, end: -10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: 0.0), weight: 1),
    ]);
  }
}

class _SpinningBorderPainter extends CustomPainter {
  final List<Color> colors;
  final double sweepAngle;
  final double glowRadius;
  final double borderRadius;
  final double strokeWidth;

  _SpinningBorderPainter({required this.colors, required this.sweepAngle, required this.glowRadius, required this.borderRadius, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = strokeWidth..shader = SweepGradient(colors: colors, transform: GradientRotation(sweepAngle)).createShader(rect);
    canvas.drawRRect(rrect, Paint()..style = PaintingStyle.stroke..strokeWidth = strokeWidth + 4..maskFilter = MaskFilter.blur(BlurStyle.normal, glowRadius)..shader = paint.shader);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _SpinningBorderPainter old) => true;
}
