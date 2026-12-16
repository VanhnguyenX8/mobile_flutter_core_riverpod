// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_logger.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Talker được tạo trong `bootstrap()` (trước cả ProviderContainer, để log
/// được lỗi khởi động) rồi override vào đây.

@ProviderFor(talker)
final talkerProvider = TalkerProvider._();

/// Talker được tạo trong `bootstrap()` (trước cả ProviderContainer, để log
/// được lỗi khởi động) rồi override vào đây.

final class TalkerProvider extends $FunctionalProvider<Talker, Talker, Talker>
    with $Provider<Talker> {
  /// Talker được tạo trong `bootstrap()` (trước cả ProviderContainer, để log
  /// được lỗi khởi động) rồi override vào đây.
  TalkerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'talkerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$talkerHash();

  @$internal
  @override
  $ProviderElement<Talker> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Talker create(Ref ref) {
    return talker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Talker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Talker>(value),
    );
  }
}

String _$talkerHash() => r'f269198bf869301375d47d1665d6790a2a5d2842';
