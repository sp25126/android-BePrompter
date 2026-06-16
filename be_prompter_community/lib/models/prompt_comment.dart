import 'package:freezed_annotation/freezed_annotation.dart';

part 'prompt_comment.freezed.dart';
part 'prompt_comment.g.dart';

@freezed
class PromptComment with _$PromptComment {
  const factory PromptComment({
    required String id,
    required String text,
    required String authorId,
    required String authorName,
    String? authorPhotoURL,
    required DateTime createdAt,
  }) = _PromptComment;

  factory PromptComment.fromJson(Map<String, dynamic> json) => _$PromptCommentFromJson(json);
}
