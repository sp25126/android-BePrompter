// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feed_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$feedRepositoryHash() => r'ecc6d582d48099a8b7b6e4c02b57d14c209f88a2';

/// See also [feedRepository].
@ProviderFor(feedRepository)
final feedRepositoryProvider = AutoDisposeProvider<FeedRepository>.internal(
  feedRepository,
  name: r'feedRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$feedRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef FeedRepositoryRef = AutoDisposeProviderRef<FeedRepository>;
String _$feedStreamHash() => r'9d0534b6655174b78fbad35c04f1121fb5288e5b';

/// See also [feedStream].
@ProviderFor(feedStream)
final feedStreamProvider = AutoDisposeStreamProvider<List<PromptPost>>.internal(
  feedStream,
  name: r'feedStreamProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$feedStreamHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef FeedStreamRef = AutoDisposeStreamProviderRef<List<PromptPost>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
