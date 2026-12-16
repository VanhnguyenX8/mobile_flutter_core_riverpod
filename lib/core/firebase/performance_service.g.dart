// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'performance_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Override trong `bootstrap` theo trạng thái Firebase.

@ProviderFor(performanceService)
final performanceServiceProvider = PerformanceServiceProvider._();

/// Override trong `bootstrap` theo trạng thái Firebase.

final class PerformanceServiceProvider
    extends
        $FunctionalProvider<
          PerformanceService,
          PerformanceService,
          PerformanceService
        >
    with $Provider<PerformanceService> {
  /// Override trong `bootstrap` theo trạng thái Firebase.
  PerformanceServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'performanceServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$performanceServiceHash();

  @$internal
  @override
  $ProviderElement<PerformanceService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PerformanceService create(Ref ref) {
    return performanceService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PerformanceService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PerformanceService>(value),
    );
  }
}

String _$performanceServiceHash() =>
    r'44e7cf49f8dadb0d603ee518e9e432250ecd8795';
