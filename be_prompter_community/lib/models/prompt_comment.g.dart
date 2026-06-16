// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prompt_comment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PromptCommentImpl _$$PromptCommentImplFromJson(Map<String, dynamic> json) =>
    _$PromptCommentImpl(
      id: json['id'] as String,
      text: json['text'] as String,
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      authorPhotoURL: json['authorPhotoURL'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$PromptCommentImplToJson(_$PromptCommentImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'text': instance.text,
      'authorId': instance.authorId,
      'authorName': instance.authorName,
      'authorPhotoURL': instance.authorPhotoURL,
      'createdAt': instance.createdAt.toIso8601String(),
    };
