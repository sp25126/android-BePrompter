// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'prompt_comment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

PromptComment _$PromptCommentFromJson(Map<String, dynamic> json) {
  return _PromptComment.fromJson(json);
}

/// @nodoc
mixin _$PromptComment {
  String get id => throw _privateConstructorUsedError;
  String get text => throw _privateConstructorUsedError;
  String get authorId => throw _privateConstructorUsedError;
  String get authorName => throw _privateConstructorUsedError;
  String? get authorPhotoURL => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $PromptCommentCopyWith<PromptComment> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PromptCommentCopyWith<$Res> {
  factory $PromptCommentCopyWith(
          PromptComment value, $Res Function(PromptComment) then) =
      _$PromptCommentCopyWithImpl<$Res, PromptComment>;
  @useResult
  $Res call(
      {String id,
      String text,
      String authorId,
      String authorName,
      String? authorPhotoURL,
      DateTime createdAt});
}

/// @nodoc
class _$PromptCommentCopyWithImpl<$Res, $Val extends PromptComment>
    implements $PromptCommentCopyWith<$Res> {
  _$PromptCommentCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? text = null,
    Object? authorId = null,
    Object? authorName = null,
    Object? authorPhotoURL = freezed,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      text: null == text
          ? _value.text
          : text // ignore: cast_nullable_to_non_nullable
              as String,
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
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PromptCommentImplCopyWith<$Res>
    implements $PromptCommentCopyWith<$Res> {
  factory _$$PromptCommentImplCopyWith(
          _$PromptCommentImpl value, $Res Function(_$PromptCommentImpl) then) =
      __$$PromptCommentImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String text,
      String authorId,
      String authorName,
      String? authorPhotoURL,
      DateTime createdAt});
}

/// @nodoc
class __$$PromptCommentImplCopyWithImpl<$Res>
    extends _$PromptCommentCopyWithImpl<$Res, _$PromptCommentImpl>
    implements _$$PromptCommentImplCopyWith<$Res> {
  __$$PromptCommentImplCopyWithImpl(
      _$PromptCommentImpl _value, $Res Function(_$PromptCommentImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? text = null,
    Object? authorId = null,
    Object? authorName = null,
    Object? authorPhotoURL = freezed,
    Object? createdAt = null,
  }) {
    return _then(_$PromptCommentImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      text: null == text
          ? _value.text
          : text // ignore: cast_nullable_to_non_nullable
              as String,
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
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PromptCommentImpl implements _PromptComment {
  const _$PromptCommentImpl(
      {required this.id,
      required this.text,
      required this.authorId,
      required this.authorName,
      this.authorPhotoURL,
      required this.createdAt});

  factory _$PromptCommentImpl.fromJson(Map<String, dynamic> json) =>
      _$$PromptCommentImplFromJson(json);

  @override
  final String id;
  @override
  final String text;
  @override
  final String authorId;
  @override
  final String authorName;
  @override
  final String? authorPhotoURL;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'PromptComment(id: $id, text: $text, authorId: $authorId, authorName: $authorName, authorPhotoURL: $authorPhotoURL, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PromptCommentImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.text, text) || other.text == text) &&
            (identical(other.authorId, authorId) ||
                other.authorId == authorId) &&
            (identical(other.authorName, authorName) ||
                other.authorName == authorName) &&
            (identical(other.authorPhotoURL, authorPhotoURL) ||
                other.authorPhotoURL == authorPhotoURL) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, text, authorId, authorName, authorPhotoURL, createdAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$PromptCommentImplCopyWith<_$PromptCommentImpl> get copyWith =>
      __$$PromptCommentImplCopyWithImpl<_$PromptCommentImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PromptCommentImplToJson(
      this,
    );
  }
}

abstract class _PromptComment implements PromptComment {
  const factory _PromptComment(
      {required final String id,
      required final String text,
      required final String authorId,
      required final String authorName,
      final String? authorPhotoURL,
      required final DateTime createdAt}) = _$PromptCommentImpl;

  factory _PromptComment.fromJson(Map<String, dynamic> json) =
      _$PromptCommentImpl.fromJson;

  @override
  String get id;
  @override
  String get text;
  @override
  String get authorId;
  @override
  String get authorName;
  @override
  String? get authorPhotoURL;
  @override
  DateTime get createdAt;
  @override
  @JsonKey(ignore: true)
  _$$PromptCommentImplCopyWith<_$PromptCommentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
