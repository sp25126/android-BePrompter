// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/prompt_post.dart';

part 'feed_repository.g.dart';

// TODO: wire Firebase after google-services.json added
class FeedRepository {
  // final FirebaseFirestore _firestore;

  FeedRepository();

  Stream<List<PromptPost>> watchFeed({int limit = 20}) {
    return Stream.value([]);
  }

  Future<void> createPrompt(PromptPost p) async {
  }

  Future<void> deletePrompt(String id) async {
  }

  Future<void> incrementViewCount(String id) async {
  }

  Stream<List<PromptPost>> watchByCategory(String category) {
    return Stream.value([]);
  }

  Stream<List<PromptPost>> searchPrompts(String query) {
    return Stream.value([]);
  }

  Stream<List<PromptPost>> watchTrending() {
    return Stream.value([]);
  }
}

@riverpod
FeedRepository feedRepository(FeedRepositoryRef ref) {
  return FeedRepository();
}

@riverpod
Stream<List<PromptPost>> feedStream(FeedStreamRef ref) {
  return ref.watch(feedRepositoryProvider).watchFeed();
}
