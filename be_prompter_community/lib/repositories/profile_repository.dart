// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/app_user.dart';
import '../models/prompt_post.dart';

part 'profile_repository.g.dart';

// TODO: wire Firebase after google-services.json added
class ProfileRepository {
  // final FirebaseFirestore _firestore;

  ProfileRepository();

  Stream<AppUser> watchUser(String uid) {
    return Stream.empty();
  }

  Future<void> updateProfile(String uid, {String? bio, String? photoURL, String? displayName}) async {
  }

  Future<void> followUser(String currentUid, String targetUid) async {
  }

  Future<void> unfollowUser(String currentUid, String targetUid) async {
  }

  Stream<bool> watchIsFollowing(String currentUid, String targetUid) {
    return Stream.value(false);
  }

  Stream<List<PromptPost>> watchUserPrompts(String uid) {
    return Stream.value([]);
  }
}

@riverpod
ProfileRepository profileRepository(ProfileRepositoryRef ref) {
  return ProfileRepository();
}
