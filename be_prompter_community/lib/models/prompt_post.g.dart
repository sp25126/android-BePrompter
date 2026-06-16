// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prompt_post.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PromptPostImpl _$$PromptPostImplFromJson(Map<String, dynamic> json) =>
    _$PromptPostImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      polishedBody: json['polishedBody'] as String?,
      aiModel: $enumDecodeNullable(_$AiModelEnumMap, json['aiModel']) ??
          AiModel.other,
      category: $enumDecodeNullable(_$CategoryEnumMap, json['category']) ??
          Category.other,
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
      authorId: json['authorId'] as String,
      authorName: json['authorName'] as String,
      authorPhotoURL: json['authorPhotoURL'] as String?,
      likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
      savesCount: (json['savesCount'] as num?)?.toInt() ?? 0,
      commentsCount: (json['commentsCount'] as num?)?.toInt() ?? 0,
      viewsCount: (json['viewsCount'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      isAIPolished: json['isAIPolished'] as bool? ?? false,
      isPremium: json['isPremium'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$PromptPostImplToJson(_$PromptPostImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'body': instance.body,
      'polishedBody': instance.polishedBody,
      'aiModel': _$AiModelEnumMap[instance.aiModel]!,
      'category': _$CategoryEnumMap[instance.category]!,
      'tags': instance.tags,
      'authorId': instance.authorId,
      'authorName': instance.authorName,
      'authorPhotoURL': instance.authorPhotoURL,
      'likesCount': instance.likesCount,
      'savesCount': instance.savesCount,
      'commentsCount': instance.commentsCount,
      'viewsCount': instance.viewsCount,
      'price': instance.price,
      'isAIPolished': instance.isAIPolished,
      'isPremium': instance.isPremium,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$AiModelEnumMap = {
  AiModel.gpt4: 'gpt4',
  AiModel.gemini: 'gemini',
  AiModel.claude: 'claude',
  AiModel.midjourney: 'midjourney',
  AiModel.grok: 'grok',
  AiModel.other: 'other',
};

const _$CategoryEnumMap = {
  Category.coding: 'coding',
  Category.writing: 'writing',
  Category.art: 'art',
  Category.research: 'research',
  Category.productivity: 'productivity',
  Category.marketing: 'marketing',
  Category.education: 'education',
  Category.business: 'business',
  Category.other: 'other',
};
