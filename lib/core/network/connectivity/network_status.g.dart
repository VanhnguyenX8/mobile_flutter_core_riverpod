// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'network_status.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(networkStatusService)
final networkStatusServiceProvider = NetworkStatusServiceProvider._();

final class NetworkStatusServiceProvider
    extends
        $FunctionalProvider<
          NetworkStatusService,
          NetworkStatusService,
          NetworkStatusService
        >
    with $Provider<NetworkStatusService> {
  NetworkStatusServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'networkStatusServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$networkStatusServiceHash();

  @$internal
  @override
  $ProviderElement<NetworkStatusService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NetworkStatusService create(Ref ref) {
    return networkStatusService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NetworkStatusService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NetworkStatusService>(value),
    );
  }
}

String _$networkStatusServiceHash() =>
    r'1bcaf496cc50f56c4ae4ff09478eca35c8031729';

/// Trạng thái mạng hiện tại. Mặc định coi là online cho tới khi có kết quả
/// kiểm tra đầu tiên (tránh banner offline nháy lên lúc mở app).

@ProviderFor(networkStatus)
final networkStatusProvider = NetworkStatusProvider._();

/// Trạng thái mạng hiện tại. Mặc định coi là online cho tới khi có kết quả
/// kiểm tra đầu tiên (tránh banner offline nháy lên lúc mở app).

final class NetworkStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<NetworkStatus>,
          NetworkStatus,
          Stream<NetworkStatus>
        >
    with $FutureModifier<NetworkStatus>, $StreamProvider<NetworkStatus> {
  /// Trạng thái mạng hiện tại. Mặc định coi là online cho tới khi có kết quả
  /// kiểm tra đầu tiên (tránh banner offline nháy lên lúc mở app).
  NetworkStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'networkStatusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$networkStatusHash();

  @$internal
  @override
  $StreamProviderElement<NetworkStatus> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<NetworkStatus> create(Ref ref) {
    return networkStatus(ref);
  }
}

String _$networkStatusHash() => r'29fade58f6e642261c28363514addbe9e90d5f73';

@ProviderFor(isOffline)
final isOfflineProvider = IsOfflineProvider._();

final class IsOfflineProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  IsOfflineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isOfflineProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isOfflineHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isOffline(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isOfflineHash() => r'e14d0efe090cae57fe65458503d52a89adbf0a4c';
