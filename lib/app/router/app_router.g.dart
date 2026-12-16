// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Router duy nhất của app. Giữ sống suốt vòng đời app (keepAlive) để không
/// mất navigation stack khi provider bị rebuild.
///
/// Router không rebuild khi trạng thái đăng nhập đổi. Thay vào đó,
/// [AuthSession] được đẩy vào `refreshListenable` để chạy lại `redirect`.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Router duy nhất của app. Giữ sống suốt vòng đời app (keepAlive) để không
/// mất navigation stack khi provider bị rebuild.
///
/// Router không rebuild khi trạng thái đăng nhập đổi. Thay vào đó,
/// [AuthSession] được đẩy vào `refreshListenable` để chạy lại `redirect`.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Router duy nhất của app. Giữ sống suốt vòng đời app (keepAlive) để không
  /// mất navigation stack khi provider bị rebuild.
  ///
  /// Router không rebuild khi trạng thái đăng nhập đổi. Thay vào đó,
  /// [AuthSession] được đẩy vào `refreshListenable` để chạy lại `redirect`.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'6f49c163b518bed739536010d10753672e8972d2';
