// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/prompt_post.dart';

part 'interaction_repository.g.dart';

// TODO: wire Firebase after google-services.json added
class InteractionRepository {
  // final FirebaseFirestore _firestore;

  InteractionRepository();

  Future<void> likePrompt(String uid, String promptId) async {
  }

  Future<void> unlikePrompt(String uid, String promptId) async {
  }

  Stream<bool> watchIsLiked(String uid, String promptId) {
    return Stream.value(false);
  }

  Future<void> savePrompt(String uid, String promptId) async {
  }

  Future<void> unsavePrompt(String uid, String promptId) async {
  }

  Stream<bool> watchIsSaved(String uid, String promptId) {
    return Stream.value(false);
  }

  Stream<List<PromptPost>> watchSavedPrompts(String uid) {
    return Stream.value([]);
  }
}

@riverpod
InteractionRepository interactionRepository(InteractionRepositoryRef ref) {
  return InteractionRepository();
}
