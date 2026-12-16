// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_repository_impl.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// REST (mặc định) hoặc Firebase Auth, theo `FlavorConfig.authBackend`.
/// Chọn Firebase nhưng Firebase chưa cấu hình thì dùng REST.

@ProviderFor(authRepository)
final authRepositoryProvider = AuthRepositoryProvider._();

/// REST (mặc định) hoặc Firebase Auth, theo `FlavorConfig.authBackend`.
/// Chọn Firebase nhưng Firebase chưa cấu hình thì dùng REST.

final class AuthRepositoryProvider
    extends $FunctionalProvider<AuthRepository, AuthRepository, AuthRepository>
    with $Provider<AuthRepository> {
  /// REST (mặc định) hoặc Firebase Auth, theo `FlavorConfig.authBackend`.
  /// Chọn Firebase nhưng Firebase chưa cấu hình thì dùng REST.
  AuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRepositoryHash();

  @$internal
  @override
  $ProviderElement<AuthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthRepository create(Ref ref) {
    return authRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRepository>(value),
    );
  }
}

String _$authRepositoryHash() => r'2ad353904bb9063e818d45a43cf6dd6ac4ebb904';

/// `null` khi backend không hỗ trợ đăng nhập mạng xã hội (REST).

@ProviderFor(socialSignIn)
final socialSignInProvider = SocialSignInProvider._();

/// `null` khi backend không hỗ trợ đăng nhập mạng xã hội (REST).

final class SocialSignInProvider
    extends $FunctionalProvider<SocialSignIn?, SocialSignIn?, SocialSignIn?>
    with $Provider<SocialSignIn?> {
  /// `null` khi backend không hỗ trợ đăng nhập mạng xã hội (REST).
  SocialSignInProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'socialSignInProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$socialSignInHash();

  @$internal
  @override
  $ProviderElement<SocialSignIn?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SocialSignIn? create(Ref ref) {
    return socialSignIn(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SocialSignIn? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SocialSignIn?>(value),
    );
  }
}

String _$socialSignInHash() => r'7663362bf82b03e6065d7039e0df4a0e832249c7';

/// `true` khi đăng nhập bằng email (Firebase), `false` khi bằng username.

@ProviderFor(authUsesEmail)
final authUsesEmailProvider = AuthUsesEmailProvider._();

/// `true` khi đăng nhập bằng email (Firebase), `false` khi bằng username.

final class AuthUsesEmailProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// `true` khi đăng nhập bằng email (Firebase), `false` khi bằng username.
  AuthUsesEmailProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authUsesEmailProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authUsesEmailHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return authUsesEmail(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$authUsesEmailHash() => r'8086dbc1dede6e90347076d3d668e02b4b9b3724';
