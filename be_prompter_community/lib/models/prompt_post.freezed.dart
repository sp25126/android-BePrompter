// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'prompt_post.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

PromptPost _$PromptPostFromJson(Map<String, dynamic> json) {
  return _PromptPost.fromJson(json);
}

/// @nodoc
mixin _$PromptPost {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get body => throw _privateConstructorUsedError;
  String? get polishedBody => throw _privateConstructorUsedError;
  AiModel get aiModel => throw _privateConstructorUsedError;
  Category get category => throw _privateConstructorUsedError;
  List<String> get tags => throw _privateConstructorUsedError;
  String get authorId => throw _privateConstructorUsedError;
  String get authorName => throw _privateConstructorUsedError;
  String? get authorPhotoURL =>
      throw _privateConstructorUsedError; // Maps to authorAvatar in user request
  int get likesCount => throw _privateConstructorUsedError;
  int get savesCount => throw _privateConstructorUsedError;
  int get commentsCount => throw _privateConstructorUsedError;
  int get viewsCount => throw _privateConstructorUsedError;
  double get price => throw _privateConstructorUsedError;
  bool get isAIPolished => throw _privateConstructorUsedError;
  bool get isPremium => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $PromptPostCopyWith<PromptPost> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PromptPostCopyWith<$Res> {
  factory $PromptPostCopyWith(
          PromptPost value, $Res Function(PromptPost) then) =
      _$PromptPostCopyWithImpl<$Res, PromptPost>;
  @useResult
  $Res call(
      {String id,
      String title,
      String body,
      String? polishedBody,
      AiModel aiModel,
      Category category,
      List<String> tags,
      String authorId,
      String authorName,
      String? authorPhotoURL,
      int likesCount,
      int savesCount,
      int commentsCount,
      int viewsCount,
      double price,
      bool isAIPolished,
      bool isPremium,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class _$PromptPostCopyWithImpl<$Res, $Val extends PromptPost>
    implements $PromptPostCopyWith<$Res> {
  _$PromptPostCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? body = null,
    Object? polishedBody = freezed,
    Object? aiModel = null,
    Object? category = null,
    Object? tags = null,
    Object? authorId = null,
    Object? authorName = null,
    Object? authorPhotoURL = freezed,
    Object? likesCount = null,
    Object? savesCount = null,
    Object? commentsCount = null,
    Object? viewsCount = null,
    Object? price = null,
    Object? isAIPolished = null,
    Object? isPremium = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      body: null == body
          ? _value.body
          : body // ignore: cast_nullable_to_non_nullable
              as String,
      polishedBody: freezed == polishedBody
          ? _value.polishedBody
          : polishedBody // ignore: cast_nullable_to_non_nullable
              as String?,
      aiModel: null == aiModel
          ? _value.aiModel
          : aiModel // ignore: cast_nullable_to_non_nullable
              as AiModel,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as Category,
      tags: null == tags
          ? _value.tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
      authorId: null == authorId
          ? _value.authorId
          : authorId // ignore: cast_nullable_to_non_nullable
              as String,
      authorName: null == authorName
          ? _value.authorName
          : authorName // ignore: cast_nullable_to_non_nullable
              as String,
      authorPhotoURL: freezed == authorPhotoURL
          ? _value.authorPhotoURL
          : authorPhotoURL // ignore: cast_nullable_to_non_nullable
              as String?,
      likesCount: null == likesCount
          ? _value.likesCount
          : likesCount // ignore: cast_nullable_to_non_nullable
              as int,
      savesCount: null == savesCount
          ? _value.savesCount
          : savesCount // ignore: cast_nullable_to_non_nullable
              as int,
      commentsCount: null == commentsCount
          ? _value.commentsCount
          : commentsCount // ignore: cast_nullable_to_non_nullable
              as int,
      viewsCount: null == viewsCount
          ? _value.viewsCount
          : viewsCount // ignore: cast_nullable_to_non_nullable
              as int,
      price: null == price
          ? _value.price
          : price // ignore: cast_nullable_to_non_nullable
              as double,
      isAIPolished: null == isAIPolished
          ? _value.isAIPolished
          : isAIPolished // ignore: cast_nullable_to_non_nullable
              as bool,
      isPremium: null == isPremium
          ? _value.isPremium
          : isPremium // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PromptPostImplCopyWith<$Res>
    implements $PromptPostCopyWith<$Res> {
  factory _$$PromptPostImplCopyWith(
          _$PromptPostImpl value, $Res Function(_$PromptPostImpl) then) =
      __$$PromptPostImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String body,
      String? polishedBody,
      AiModel aiModel,
      Category category,
      List<String> tags,
      String authorId,
      String authorName,
      String? authorPhotoURL,
      int likesCount,
      int savesCount,
      int commentsCount,
      int viewsCount,
      double price,
      bool isAIPolished,
      bool isPremium,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class __$$PromptPostImplCopyWithImpl<$Res>
    extends _$PromptPostCopyWithImpl<$Res, _$PromptPostImpl>
    implements _$$PromptPostImplCopyWith<$Res> {
  __$$PromptPostImplCopyWithImpl(
      _$PromptPostImpl _value, $Res Function(_$PromptPostImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? body = null,
    Object? polishedBody = freezed,
    Object? aiModel = null,
    Object? category = null,
    Object? tags = null,
    Object? authorId = null,
    Object? authorName = null,
    Object? authorPhotoURL = freezed,
    Object? likesCount = null,
    Object? savesCount = null,
    Object? commentsCount = null,
    Object? viewsCount = null,
    Object? price = null,
    Object? isAIPolished = null,
    Object? isPremium = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$PromptPostImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      body: null == body
          ? _value.body
          : body // ignore: cast_nullable_to_non_nullable
              as String,
      polishedBody: freezed == polishedBody
          ? _value.polishedBody
          : polishedBody // ignore: cast_nullable_to_non_nullable
              as String?,
      aiModel: null == aiModel
          ? _value.aiModel
          : aiModel // ignore: cast_nullable_to_non_nullable
              as AiModel,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as Category,
      tags: null == tags
          ? _value._tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
      authorId: null == authorId
          ? _value.authorId
          : authorId // ignore: cast_nullable_to_non_nullable
              as String,
      authorName: null == authorName
          ? _value.authorName
          : authorName // ignore: cast_nullable_to_non_nullable
              as String,
      authorPhotoURL: freezed == authorPhotoURL
          ? _value.authorPhotoURL
          : authorPhotoURL // ignore: cast_nullable_to_non_nullable
              as String?,
      likesCount: null == likesCount
          ? _value.likesCount
          : likesCount // ignore: cast_nullable_to_non_nullable
              as int,
      savesCount: null == savesCount
          ? _value.savesCount
          : savesCount // ignore: cast_nullable_to_non_nullable
              as int,
      commentsCount: null == commentsCount
          ? _value.commentsCount
          : commentsCount // ignore: cast_nullable_to_non_nullable
              as int,
      viewsCount: null == viewsCount
          ? _value.viewsCount
          : viewsCount // ignore: cast_nullable_to_non_nullable
              as int,
      price: null == price
          ? _value.price
          : price // ignore: cast_nullable_to_non_nullable
              as double,
      isAIPolished: null == isAIPolished
          ? _value.isAIPolished
          : isAIPolished // ignore: cast_nullable_to_non_nullable
              as bool,
      isPremium: null == isPremium
          ? _value.isPremium
          : isPremium // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PromptPostImpl implements _PromptPost {
  const _$PromptPostImpl(
      {required this.id,
      required this.title,
      required this.body,
      this.polishedBody,
      this.aiModel = AiModel.other,
      this.category = Category.other,
      final List<String> tags = const [],
      required this.authorId,
      required this.authorName,
      this.authorPhotoURL,
      this.likesCount = 0,
      this.savesCount = 0,
      this.commentsCount = 0,
      this.viewsCount = 0,
      this.price = 0.0,
      this.isAIPolished = false,
      this.isPremium = false,
      required this.createdAt,
      required this.updatedAt})
      : _tags = tags;

  factory _$PromptPostImpl.fromJson(Map<String, dynamic> json) =>
      _$$PromptPostImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String body;
  @override
  final String? polishedBody;
  @override
  @JsonKey()
  final AiModel aiModel;
  @override
  @JsonKey()
  final Category category;
  final List<String> _tags;
  @override
  @JsonKey()
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  @override
  final String authorId;
  @override
  final String authorName;
  @override
  final String? authorPhotoURL;
// Maps to authorAvatar in user request
  @override
  @JsonKey()
  final int likesCount;
  @override
  @JsonKey()
  final int savesCount;
  @override
  @JsonKey()
  final int commentsCount;
  @override
  @JsonKey()
  final int viewsCount;
  @override
  @JsonKey()
  final double price;
  @override
  @JsonKey()
  final bool isAIPolished;
  @override
  @JsonKey()
  final bool isPremium;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'PromptPost(id: $id, title: $title, body: $body, polishedBody: $polishedBody, aiModel: $aiModel, category: $category, tags: $tags, authorId: $authorId, authorName: $authorName, authorPhotoURL: $authorPhotoURL, likesCount: $likesCount, savesCount: $savesCount, commentsCount: $commentsCount, viewsCount: $viewsCount, price: $price, isAIPolished: $isAIPolished, isPremium: $isPremium, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PromptPostImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.body, body) || other.body == body) &&
            (identical(other.polishedBody, polishedBody) ||
                other.polishedBody == polishedBody) &&
            (identical(other.aiModel, aiModel) || other.aiModel == aiModel) &&
            (identical(other.category, category) ||
                other.category == category) &&
            const DeepCollectionEquality().equals(other._tags, _tags) &&
            (identical(other.authorId, authorId) ||
                other.authorId == authorId) &&
            (identical(other.authorName, authorName) ||
                other.authorName == authorName) &&
            (identical(other.authorPhotoURL, authorPhotoURL) ||
                other.authorPhotoURL == authorPhotoURL) &&
            (identical(other.likesCount, likesCount) ||
                other.likesCount == likesCount) &&
            (identical(other.savesCount, savesCount) ||
                other.savesCount == savesCount) &&
            (identical(other.commentsCount, commentsCount) ||
                other.commentsCount == commentsCount) &&
            (identical(other.viewsCount, viewsCount) ||
                other.viewsCount == viewsCount) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.isAIPolished, isAIPolished) ||
                other.isAIPolished == isAIPolished) &&
            (identical(other.isPremium, isPremium) ||
                other.isPremium == isPremium) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        title,
        body,
        polishedBody,
        aiModel,
        category,
        const DeepCollectionEquality().hash(_tags),
        authorId,
        authorName,
        authorPhotoURL,
        likesCount,
        savesCount,
        commentsCount,
        viewsCount,
        price,
        isAIPolished,
        isPremium,
        createdAt,
        updatedAt
      ]);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$PromptPostImplCopyWith<_$PromptPostImpl> get copyWith =>
      __$$PromptPostImplCopyWithImpl<_$PromptPostImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PromptPostImplToJson(
      this,
    );
  }
}

abstract class _PromptPost implements PromptPost {
  const factory _PromptPost(
      {required final String id,
      required final String title,
      required final String body,
      final String? polishedBody,
      final AiModel aiModel,
      final Category category,
      final List<String> tags,
      required final String authorId,
      required final String authorName,
      final String? authorPhotoURL,
      final int likesCount,
      final int savesCount,
      final int commentsCount,
      final int viewsCount,
      final double price,
      final bool isAIPolished,
      final bool isPremium,
      required final DateTime createdAt,
      required final DateTime updatedAt}) = _$PromptPostImpl;

  factory _PromptPost.fromJson(Map<String, dynamic> json) =
      _$PromptPostImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get body;
  @override
  String? get polishedBody;
  @override
  AiModel get aiModel;
  @override
  Category get category;
  @override
  List<String> get tags;
  @override
  String get authorId;
  @override
  String get authorName;
  @override
  String? get authorPhotoURL;
  @override // Maps to authorAvatar in user request
  int get likesCount;
  @override
  int get savesCount;
  @override
  int get commentsCount;
  @override
  int get viewsCount;
  @override
  double get price;
  @override
  bool get isAIPolished;
  @override
  bool get isPremium;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  @JsonKey(ignore: true)
  _$$PromptPostImplCopyWith<_$PromptPostImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
