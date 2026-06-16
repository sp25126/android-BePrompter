import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_auth_db.dart';
import '../models/user_model.dart';

/// Global current user provider — null means not logged in
final currentUserProvider = StateNotifierProvider<AuthNotifier, UserModel?>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<UserModel?> {
  AuthNotifier() : super(LocalAuthDb.getCurrentUser());

  Future<AuthResult> login(String identifier, String password) async {
    final result = await LocalAuthDb.login(
      identifier: identifier,
      password: password,
    );
    if (result.isSuccess) {
      state = result.user;
    }
    return result;
  }

  Future<AuthResult> register({
    required String username,
    required String email,
    required String displayName,
    required String password,
  }) async {
    final result = await LocalAuthDb.register(
      username: username,
      email: email,
      displayName: displayName,
      password: password,
    );
    if (result.isSuccess) {
      state = result.user;
    }
    return result;
  }

  Future<void> logout() async {
    await LocalAuthDb.logout();
    state = null;
  }

  // Refresh current user from Hive (useful after profile updates)
  void refresh() {
    state = LocalAuthDb.getCurrentUser();
  }

  bool get isLoggedIn => state != null;
}
