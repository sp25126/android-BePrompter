// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/prompt_comment.dart';

part 'comment_repository.g.dart';

// TODO: wire Firebase after google-services.json added
class CommentRepository {
  // final FirebaseFirestore _firestore;

  CommentRepository();

  Stream<List<PromptComment>> watchComments(String promptId) {
    return Stream.value([]);
  }

  Future<void> addComment(String promptId, PromptComment c) async {
  }

  Future<void> deleteComment(String promptId, String commentId) async {
  }
}

@riverpod
CommentRepository commentRepository(CommentRepositoryRef ref) {
  return CommentRepository();
}
