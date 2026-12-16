// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flavor_config.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Phải được override trong `bootstrap()`. Đọc provider này khi chưa override
/// là lỗi lập trình, nên ném [StateError] để lộ ra ngay lúc dev.

@ProviderFor(flavorConfig)
final flavorConfigProvider = FlavorConfigProvider._();

/// Phải được override trong `bootstrap()`. Đọc provider này khi chưa override
/// là lỗi lập trình, nên ném [StateError] để lộ ra ngay lúc dev.

final class FlavorConfigProvider
    extends $FunctionalProvider<FlavorConfig, FlavorConfig, FlavorConfig>
    with $Provider<FlavorConfig> {
  /// Phải được override trong `bootstrap()`. Đọc provider này khi chưa override
  /// là lỗi lập trình, nên ném [StateError] để lộ ra ngay lúc dev.
  FlavorConfigProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'flavorConfigProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$flavorConfigHash();

  @$internal
  @override
  $ProviderElement<FlavorConfig> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FlavorConfig create(Ref ref) {
    return flavorConfig(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FlavorConfig value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FlavorConfig>(value),
    );
  }
}

String _$flavorConfigHash() => r'e9d225faab2839bd2feee70c99dd73d12f0fb146';
