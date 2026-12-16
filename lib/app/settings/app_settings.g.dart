// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appSettingsStorage)
final appSettingsStorageProvider = AppSettingsStorageProvider._();

final class AppSettingsStorageProvider
    extends
        $FunctionalProvider<
          AppSettingsStorage,
          AppSettingsStorage,
          AppSettingsStorage
        >
    with $Provider<AppSettingsStorage> {
  AppSettingsStorageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appSettingsStorageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appSettingsStorageHash();

  @$internal
  @override
  $ProviderElement<AppSettingsStorage> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AppSettingsStorage create(Ref ref) {
    return appSettingsStorage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppSettingsStorage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppSettingsStorage>(value),
    );
  }
}

String _$appSettingsStorageHash() =>
    r'84a372cc4ac2bc26c6a23e476ef2c57f571e7ea3';

/// Cài đặt đọc sẵn trong `bootstrap()` (trước frame đầu tiên) để không bị
/// nháy theme/ngôn ngữ lúc mở app.

@ProviderFor(initialAppSettings)
final initialAppSettingsProvider = InitialAppSettingsProvider._();

/// Cài đặt đọc sẵn trong `bootstrap()` (trước frame đầu tiên) để không bị
/// nháy theme/ngôn ngữ lúc mở app.

final class InitialAppSettingsProvider
    extends $FunctionalProvider<AppSettings, AppSettings, AppSettings>
    with $Provider<AppSettings> {
  /// Cài đặt đọc sẵn trong `bootstrap()` (trước frame đầu tiên) để không bị
  /// nháy theme/ngôn ngữ lúc mở app.
  InitialAppSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'initialAppSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$initialAppSettingsHash();

  @$internal
  @override
  $ProviderElement<AppSettings> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppSettings create(Ref ref) {
    return initialAppSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppSettings>(value),
    );
  }
}

String _$initialAppSettingsHash() =>
    r'752ffa723905a5678aff3a7183138f45ef5077e5';

@ProviderFor(AppSettingsController)
final appSettingsControllerProvider = AppSettingsControllerProvider._();

final class AppSettingsControllerProvider
    extends $NotifierProvider<AppSettingsController, AppSettings> {
  AppSettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appSettingsControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appSettingsControllerHash();

  @$internal
  @override
  AppSettingsController create() => AppSettingsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppSettings>(value),
    );
  }
}

String _$appSettingsControllerHash() =>
    r'58e851a4e501ff7f4640755248309eb62575886d';

abstract class _$AppSettingsController extends $Notifier<AppSettings> {
  AppSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppSettings, AppSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppSettings, AppSettings>,
              AppSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
