// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Nguồn sự thật duy nhất về phiên đăng nhập trong UI.
///
/// - Lúc tạo: khôi phục phiên từ token đã lưu.
/// - Nghe `AuthRepository.sessionEnded`: refresh token bị từ chối ở bất kỳ
///   request nào cũng chuyển về [Unauthenticated] (router tự về Login).

@ProviderFor(AuthSession)
final authSessionProvider = AuthSessionProvider._();

/// Nguồn sự thật duy nhất về phiên đăng nhập trong UI.
///
/// - Lúc tạo: khôi phục phiên từ token đã lưu.
/// - Nghe `AuthRepository.sessionEnded`: refresh token bị từ chối ở bất kỳ
///   request nào cũng chuyển về [Unauthenticated] (router tự về Login).
final class AuthSessionProvider
    extends $NotifierProvider<AuthSession, AuthState> {
  /// Nguồn sự thật duy nhất về phiên đăng nhập trong UI.
  ///
  /// - Lúc tạo: khôi phục phiên từ token đã lưu.
  /// - Nghe `AuthRepository.sessionEnded`: refresh token bị từ chối ở bất kỳ
  ///   request nào cũng chuyển về [Unauthenticated] (router tự về Login).
  AuthSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authSessionHash();

  @$internal
  @override
  AuthSession create() => AuthSession();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthState>(value),
    );
  }
}

String _$authSessionHash() => r'b2dff0c80ad8fc4b6452e7df64a608183906e9a6';

/// Nguồn sự thật duy nhất về phiên đăng nhập trong UI.
///
/// - Lúc tạo: khôi phục phiên từ token đã lưu.
/// - Nghe `AuthRepository.sessionEnded`: refresh token bị từ chối ở bất kỳ
///   request nào cũng chuyển về [Unauthenticated] (router tự về Login).

abstract class _$AuthSession extends $Notifier<AuthState> {
  AuthState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AuthState, AuthState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AuthState, AuthState>,
              AuthState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
