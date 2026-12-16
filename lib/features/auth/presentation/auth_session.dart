import 'dart:async';

import 'package:meta/meta.dart';
import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/core/notifications/push_token_registrar.dart';
import 'package:mobile_flutter_core/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mobile_flutter_core/features/auth/domain/entities/user.dart';
import 'package:mobile_flutter_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_session.g.dart';

/// Trạng thái đăng nhập mà router dựa vào để redirect.
@immutable
sealed class AuthState {
  const new();
}

/// Đang khôi phục phiên lúc mở app (hiện splash).
final class AuthUnknown extends AuthState {
  const new();
}

final class Authenticated extends AuthState {
  const new(this.user);

  final User user;
}

final class Unauthenticated extends AuthState {
  const new({this.reason});

  /// `null` khi chưa từng đăng nhập (mở app lần đầu).
  final SessionEndReason? reason;
}

/// Nguồn sự thật duy nhất về phiên đăng nhập trong UI.
///
/// - Lúc tạo: khôi phục phiên từ token đã lưu.
/// - Nghe `AuthRepository.sessionEnded`: refresh token bị từ chối ở bất kỳ
///   request nào cũng chuyển về [Unauthenticated] (router tự về Login).
@Riverpod(keepAlive: true)
class AuthSession extends _$AuthSession {
  @override
  AuthState build() {
    final repository = ref.watch(authRepositoryProvider);
    final sub = repository.sessionEnded.listen((reason) {
      state = Unauthenticated(reason: reason);
    });
    ref.onDispose(sub.cancel);
    unawaited(_restore(repository));
    return const AuthUnknown();
  }

  Future<void> _restore(AuthRepository repository) async {
    final result = await repository.restoreSession();
    // Phiên có thể đã kết thúc (hoặc provider bị huỷ) trong lúc chờ.
    if (!ref.mounted || state is! AuthUnknown) return;
    state = switch (result) {
      Success(value: final user?) => Authenticated(user),
      _ => const Unauthenticated(),
    };
  }

  /// Gọi sau khi đăng nhập thành công.
  void signedIn(User user) => state = Authenticated(user);

  Future<void> logout() async {
    // Huỷ push token phía server trước, khi request còn access token.
    await ref.read(pushTokenRegistrarProvider).unregister();
    await ref.read(authRepositoryProvider).logout();
    if (ref.mounted) {
      state = const Unauthenticated(reason: SessionEndReason.loggedOut);
    }
  }

  /// Gọi khi app quay lại foreground: kiểm tra phiên với server (access token
  /// hết hạn thì AuthInterceptor tự refresh) và cập nhật thông tin user.
  /// Lỗi mạng thì giữ nguyên phiên.
  Future<void> revalidate() async {
    if (state is! Authenticated) return;
    final result = await ref.read(authRepositoryProvider).restoreSession();
    if (!ref.mounted || state is! Authenticated) return;
    switch (result) {
      case Success(value: final user?):
        state = Authenticated(user);
      case Success(value: null):
        state = const Unauthenticated(reason: SessionEndReason.expired);
      case Err():
        break;
    }
  }
}
