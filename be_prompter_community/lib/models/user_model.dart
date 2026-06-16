import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0)
  String id; // UUID generated on register

  @HiveField(1)
  String username; // unique, lowercase

  @HiveField(2)
  String email; // unique, lowercase

  @HiveField(3)
  String passwordHash; // SHA-256 hash — never store plain

  @HiveField(4)
  String displayName; // shown in UI

  @HiveField(5)
  String bio; // optional

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  int beCoins; // starts at 50

  @HiveField(8)
  List<String> savedPromptIds; // local saves

  @HiveField(9)
  List<String> likedPromptIds; // local likes

  @HiveField(10)
  String? avatarColor; // hex string for gradient avatar

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.passwordHash,
    required this.displayName,
    this.bio = '',
    required this.createdAt,
    this.beCoins = 50,
    this.savedPromptIds = const [],
    this.likedPromptIds = const [],
    this.avatarColor,
  });
}
