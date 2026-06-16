import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';

class LocalAuthDb {
  static const String _boxName = 'bp_users';
  static const String _sessionBoxName = 'bp_session';
  static const String _sessionKey = 'bp_current_user_id';
  static late Box<UserModel> _box;
  static late Box<String> _sessionBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    // Register the adapter if not already registered
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(UserModelAdapter());
    }
    _box = await Hive.openBox<UserModel>(_boxName);
    _sessionBox = await Hive.openBox<String>(_sessionBoxName);

    // Seed demo account if box is empty
    if (_box.isEmpty) {
      await register(
        username: 'probro',
        email: 'test123@prompt.com',
        displayName: 'Pro Bro',
        password: 'test@456',
      );
      debugPrint('Demo account seeded: test123@prompt.com / test@456');
    }
  }

  // ── REGISTER ──
  static Future<AuthResult> register({
    required String username,
    required String email,
    required String displayName,
    required String password,
  }) async {
    // Basic structural validation
    if (username.trim().length < 3) {
      return const AuthResult.failure('Username must be at least 3 characters.');
    }
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
      return const AuthResult.failure('Username can only contain letters, numbers, and underscore.');
    }
    if (!email.contains('@') || !email.contains('.')) {
      return const AuthResult.failure('Please enter a valid email address.');
    }
    if (password.length < 6) {
      return const AuthResult.failure('Password must be at least 6 characters.');
    }

    // Check for existing users by username OR email
    final usernameTaken = _box.values.any(
      (u) => u.username.toLowerCase() == username.toLowerCase().trim(),
    );
    if (usernameTaken) {
      return AuthResult.failure('Username "$username" is already taken.');
    }

    final emailTaken = _box.values.any(
      (u) => u.email.toLowerCase() == email.toLowerCase().trim(),
    );
    if (emailTaken) {
      return const AuthResult.failure('An account with this email already exists.');
    }

    // Create and store the new user
    final newUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: username.toLowerCase().trim(),
      email: email.toLowerCase().trim(),
      passwordHash: _hashPassword(password),
      displayName: displayName.trim(),
      createdAt: DateTime.now(),
      beCoins: 50,
      savedPromptIds: [],
      likedPromptIds: [],
      avatarColor: _generateAvatarColor(username),
    );

    await _box.put(newUser.id, newUser);
    await _saveSession(newUser.id);
    return AuthResult.success(newUser);
  }

  // ── LOGIN ──
  static Future<AuthResult> login({
    required String identifier, // email or username
    required String password,
  }) async {
    final clean = identifier.toLowerCase().trim();
    if (clean.isEmpty || password.isEmpty) {
      return const AuthResult.failure('Fields cannot be empty.');
    }

    UserModel? user;
    try {
      user = _box.values.firstWhere(
        (u) => u.email == clean || u.username == clean,
      );
    } catch (_) {
      user = null;
    }

    if (user == null) {
      return const AuthResult.failure('No account found with that identifier.');
    }

    if (user.passwordHash != _hashPassword(password)) {
      return const AuthResult.failure('Invalid password.');
    }

    await _saveSession(user.id);
    return AuthResult.success(user);
  }

  // ── PROFILE UPDATE ──
  static Future<void> updateProfile({
    required String userId,
    String? displayName,
    String? bio,
    String? avatarColor,
  }) async {
    final user = _box.get(userId);
    if (user == null) return;
    if (displayName != null) user.displayName = displayName;
    if (bio != null) user.bio = bio;
    if (avatarColor != null) user.avatarColor = avatarColor;
    await user.save();
  }

  // ── LIKES & SAVES ──
  static Future<void> toggleSave(String userId, String promptId) async {
    final user = _box.get(userId);
    if (user == null) return;
    
    // Create actual copies since Hive doesn't always track mutations of internal lists perfectly
    final currentSaves = List<String>.from(user.savedPromptIds);
    if (currentSaves.contains(promptId)) {
      currentSaves.remove(promptId);
    } else {
      currentSaves.add(promptId);
    }
    user.savedPromptIds = currentSaves;
    await user.save();
  }

  static Future<void> toggleLike(String userId, String promptId) async {
    final user = _box.get(userId);
    if (user == null) return;
    
    final currentLikes = List<String>.from(user.likedPromptIds);
    if (currentLikes.contains(promptId)) {
      currentLikes.remove(promptId);
    } else {
      currentLikes.add(promptId);
    }
    user.likedPromptIds = currentLikes;
    await user.save();
  }

  // ── SESSION ──
  static Future<void> _saveSession(String userId) async {
    await _sessionBox.put(_sessionKey, userId);
  }

  static UserModel? getCurrentUser() {
    final userId = _sessionBox.get(_sessionKey);
    if (userId == null) return null;
    return _box.get(userId);
  }

  static bool get isLoggedIn => getCurrentUser() != null;

  static Future<void> logout() async {
    await _sessionBox.delete(_sessionKey);
  }

  // ── HELPERS ──
  static String _hashPassword(String password) {
    const salt = 'bp_salt_2025';
    final bytes = utf8.encode(password + salt);
    return sha256.convert(bytes).toString();
  }

  static String _generateAvatarColor(String username) {
    final hue = (username.hashCode.abs() % 360).toDouble();
    final color = HSLColor.fromAHSL(1.0, hue, 0.65, 0.45).toColor();
    return color.value.toRadixString(16);
  }
}

class AuthResult {
  final bool isSuccess;
  final UserModel? user;
  final String? error;

  const AuthResult.success(this.user) : isSuccess = true, error = null;
  const AuthResult.failure(this.error) : isSuccess = false, user = null;
}
