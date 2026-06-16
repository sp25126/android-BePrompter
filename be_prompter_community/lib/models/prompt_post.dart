import 'package:freezed_annotation/freezed_annotation.dart';

part 'prompt_post.freezed.dart';
part 'prompt_post.g.dart';

enum AiModel { gpt4, gemini, claude, midjourney, grok, other }
enum Category { coding, writing, art, research, productivity, marketing, education, business, other }

@freezed
class PromptPost with _$PromptPost {
  const factory PromptPost({
    required String id,
    required String title,
    required String body,
    String? polishedBody,
    @Default(AiModel.other) AiModel aiModel,
    @Default(Category.other) Category category,
    @Default([]) List<String> tags,
    required String authorId,
    required String authorName,
    String? authorPhotoURL, // Maps to authorAvatar in user request
    @Default(0) int likesCount,
    @Default(0) int savesCount,
    @Default(0) int commentsCount,
    @Default(0) int viewsCount,
    @Default(0.0) double price,
    @Default(false) bool isAIPolished,
    @Default(false) bool isPremium,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _PromptPost;

  factory PromptPost.fromJson(Map<String, dynamic> json) => _$PromptPostFromJson(json);
}
