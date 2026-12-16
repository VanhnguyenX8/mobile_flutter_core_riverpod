import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mobile_flutter_core/features/auth/domain/entities/user.dart';
import 'package:mobile_flutter_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_flutter_core/features/auth/presentation/auth_session.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_controllers.g.dart';

/// Trạng thái submit của form Login: loading → data / error (Failure).
@riverpod
class LoginController extends _$LoginController {
  @override
  FutureOr<void> build() {}

  /// Trả về `true` khi đăng nhập thành công. Router tự điều hướng khi
  /// [AuthSession] chuyển sang `Authenticated`.
  Future<bool> submit({
    required String username,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(authRepositoryProvider)
        .login(username: username, password: password);
    return _complete(result);
  }

  /// Đăng nhập Google/Apple. User huỷ thì về trạng thái ban đầu, không báo
  /// lỗi.
  Future<bool> submitSocial(
    SocialSignIn social,
    SocialProvider provider,
  ) async {
    state = const AsyncLoading();
    final result = await social.signInWith(provider);
    if (result case Err(failure: CancelledFailure())) {
      if (ref.mounted) state = const AsyncData(null);
      return false;
    }
    return _complete(result);
  }

  bool _complete(Result<User> result) {
    if (!ref.mounted) return false;
    switch (result) {
      case Success(:final value):
        state = const AsyncData(null);
        ref.read(authSessionProvider.notifier).signedIn(value);
        return true;
      case Err(:final failure):
        state = AsyncError(failure, StackTrace.current);
        return false;
    }
  }
}

@riverpod
class RegisterController extends _$RegisterController {
  @override
  FutureOr<void> build() {}

  Future<bool> submit(RegisterParams params) async {
    state = const AsyncLoading();
    final result = await ref.read(authRepositoryProvider).register(params);
    if (!ref.mounted) return false;
    state = switch (result) {
      Success() => const AsyncData(null),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    };
    return result is Success;
  }
}
