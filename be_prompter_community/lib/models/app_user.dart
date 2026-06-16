import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';
part 'app_user.g.dart';

@freezed
class AppUser with _$AppUser {
  const factory AppUser({
    required String uid,
    required String displayName,
    required String email,
    String? photoURL,
    String? bio,
    @Default(0) int followersCount,
    @Default(0) int followingCount,
    @Default(0) int promptsCount,
    @Default(0) int beCoins,
    required DateTime createdAt,
    @Default(false) bool isVerified,
  }) = _AppUser;

  factory AppUser.fromJson(Map<String, dynamic> json) => _$AppUserFromJson(json);
}
