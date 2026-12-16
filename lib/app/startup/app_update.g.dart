// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_update.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tính trong `bootstrap` (Remote Config + version của app) rồi override.

@ProviderFor(appUpdate)
final appUpdateProvider = AppUpdateProvider._();

/// Tính trong `bootstrap` (Remote Config + version của app) rồi override.

final class AppUpdateProvider
    extends
        $FunctionalProvider<AppUpdateStatus, AppUpdateStatus, AppUpdateStatus>
    with $Provider<AppUpdateStatus> {
  /// Tính trong `bootstrap` (Remote Config + version của app) rồi override.
  AppUpdateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appUpdateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appUpdateHash();

  @$internal
  @override
  $ProviderElement<AppUpdateStatus> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppUpdateStatus create(Ref ref) {
    return appUpdate(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppUpdateStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppUpdateStatus>(value),
    );
  }
}

String _$appUpdateHash() => r'c759746f4f3b6004e54d5093d03847f6a1acc2de';
