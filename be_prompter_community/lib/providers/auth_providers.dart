import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum CardBorderState {
  idle,
  emailTyping,
  passwordTyping,
  success,
  error,
}

class BorderStateConfig {
  final List<Color> colors;
  final double glowIntensity;
  final Duration duration;
  final bool isPulsing;

  BorderStateConfig({
    required this.colors,
    required this.glowIntensity,
    required this.duration,
    required this.isPulsing,
  });

  factory BorderStateConfig.from(CardBorderState state) {
    switch (state) {
      case CardBorderState.idle:
        return BorderStateConfig(
          colors: [
            const Color(0xFF1E293B), // Slate 800
            const Color(0xFF334155), // Slate 700
            const Color(0xFF475569), // Slate 600
            const Color(0xFF1E293B),
          ],
          glowIntensity: 0.1,
          duration: const Duration(seconds: 5),
          isPulsing: false,
        );
      case CardBorderState.emailTyping:
        return BorderStateConfig(
          colors: [
            const Color(0xFF60A5FA), // Blue 400
            const Color(0xFF3B82F6), // Blue 500
            const Color(0xFF93C5FD), // Blue 300
            const Color(0xFF60A5FA),
          ],
          glowIntensity: 0.45,
          duration: const Duration(milliseconds: 2000),
          isPulsing: false,
        );
      case CardBorderState.passwordTyping:
        return BorderStateConfig(
          colors: [
            const Color(0xFFFACC15), // Yellow 400 (Electric)
            const Color(0xFF4ADE80), // Green 400 (Security)
            const Color(0xFF22D3EE), // Cyan 400
            const Color(0xFFFACC15),
          ],
          glowIntensity: 0.6,
          duration: const Duration(milliseconds: 1600),
          isPulsing: false,
        );
      case CardBorderState.success:
        return BorderStateConfig(
          colors: [
            const Color(0xFFFFFFFF),
            const Color(0xFF4ADE80),
            const Color(0xFF34D399),
            const Color(0xFFFFFFFF),
          ],
          glowIntensity: 1.0,
          duration: const Duration(milliseconds: 800),
          isPulsing: false,
        );
      case CardBorderState.error:
        return BorderStateConfig(
          colors: [
            const Color(0xFFEF4444),
            const Color(0xFFF87171),
            const Color(0xFFEF4444),
          ],
          glowIntensity: 0.8,
          duration: const Duration(milliseconds: 500),
          isPulsing: true,
        );
    }
  }
}

class CardBorderNotifier extends Notifier<CardBorderState> {
  @override
  CardBorderState build() => CardBorderState.idle;
  void set(CardBorderState val) => state = val;
}

final cardBorderStateProvider = NotifierProvider<CardBorderNotifier, CardBorderState>(CardBorderNotifier.new);

class TurbulenceNotifier extends Notifier<double> {
  @override
  double build() => 0.0;
  void set(double val) => state = val;
}

final turbulenceProvider = NotifierProvider<TurbulenceNotifier, double>(TurbulenceNotifier.new);

class AuthLoadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool val) => state = val;
}

final authLoadingProvider = NotifierProvider<AuthLoadingNotifier, bool>(AuthLoadingNotifier.new);
