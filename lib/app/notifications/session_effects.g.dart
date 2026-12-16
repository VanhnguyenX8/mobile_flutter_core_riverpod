// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_effects.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Việc chạy theo phiên đăng nhập, ngoài UI:
/// - Đăng nhập: gắn user id cho Crashlytics/Analytics, đăng ký push token,
///   subscribe lại topic.
/// - Kết thúc phiên: bỏ user id. Hết phiên ngoài ý muốn thì huỷ push token
///   trên máy (đăng xuất chủ động đã huỷ trong `AuthSession.logout`).
///
/// `App` watch provider này để nó sống suốt vòng đời app.

@ProviderFor(sessionEffects)
final sessionEffectsProvider = SessionEffectsProvider._();

/// Việc chạy theo phiên đăng nhập, ngoài UI:
/// - Đăng nhập: gắn user id cho Crashlytics/Analytics, đăng ký push token,
///   subscribe lại topic.
/// - Kết thúc phiên: bỏ user id. Hết phiên ngoài ý muốn thì huỷ push token
///   trên máy (đăng xuất chủ động đã huỷ trong `AuthSession.logout`).
///
/// `App` watch provider này để nó sống suốt vòng đời app.

final class SessionEffectsProvider extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Việc chạy theo phiên đăng nhập, ngoài UI:
  /// - Đăng nhập: gắn user id cho Crashlytics/Analytics, đăng ký push token,
  ///   subscribe lại topic.
  /// - Kết thúc phiên: bỏ user id. Hết phiên ngoài ý muốn thì huỷ push token
  ///   trên máy (đăng xuất chủ động đã huỷ trong `AuthSession.logout`).
  ///
  /// `App` watch provider này để nó sống suốt vòng đời app.
  SessionEffectsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionEffectsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionEffectsHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return sessionEffects(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$sessionEffectsHash() => r'04399bc6aa53a6597d77f8b3f58be7b87ff123bd';
