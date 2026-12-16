import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_flutter_core/app/router/routes.dart';
import 'package:mobile_flutter_core/app/startup/app_update.dart';
import 'package:mobile_flutter_core/core/firebase/analytics_service.dart';
import 'package:mobile_flutter_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_flutter_core/features/auth/presentation/auth_session.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Router duy nhất của app. Giữ sống suốt vòng đời app (keepAlive) để không
/// mất navigation stack khi provider bị rebuild.
///
/// Router không rebuild khi trạng thái đăng nhập đổi. Thay vào đó,
/// [AuthSession] được đẩy vào `refreshListenable` để chạy lại `redirect`.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final auth = ValueNotifier<AuthState>(ref.read(authSessionProvider));
  final updateRequired = ref.watch(appUpdateProvider).isRequired;
  ref.listen(authSessionProvider, (_, next) => auth.value = next);

  final router = GoRouter(
    initialLocation: SplashRoute.path,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: auth,
    routes: $appRoutes,
    observers: [AnalyticsRouteObserver(ref.watch(analyticsServiceProvider))],
    redirect: (context, state) =>
        authRedirect(auth.value, state.uri, updateRequired: updateRequired),
  );
  ref.onDispose(() {
    router.dispose();
    auth.dispose();
  });
  return router;
}

/// Quyết định điều hướng theo trạng thái đăng nhập (hàm thuần, dễ test).
/// Trả về `null` khi giữ nguyên trang hiện tại.
///
/// - Cần cập nhật app: luôn ở màn Force update.
/// - Chưa biết (đang khôi phục phiên): ở Splash, nhớ trang định mở.
/// - Chưa đăng nhập: chỉ được ở Login/Register.
/// - Đã đăng nhập: rời Splash/Login/Register, về trang định mở hoặc Home.
@visibleForTesting
String? authRedirect(AuthState auth, Uri uri, {bool updateRequired = false}) {
  final path = uri.path;
  // Force update chặn mọi trang, kể cả khi chưa đăng nhập.
  if (updateRequired) {
    return path == ForceUpdateRoute.path ? null : ForceUpdateRoute.path;
  }
  final onSplash = path == SplashRoute.path;
  final onAuthPage = path == LoginRoute.path || path == RegisterRoute.path;
  final pending = _safeTarget(uri.queryParameters['from']);

  switch (auth) {
    case AuthUnknown():
      return onSplash ? null : SplashRoute(from: _target(uri)).location;
    case Unauthenticated(:final reason):
      if (onAuthPage) return null;
      // Chủ động đăng xuất thì không giữ trang cũ (có thể là user khác
      // đăng nhập sau). Hết phiên thì đăng nhập lại xong quay về chỗ cũ.
      final from = reason == SessionEndReason.loggedOut
          ? null
          : (onSplash ? pending : _target(uri));
      return LoginRoute(from: from).location;
    case Authenticated():
      if (onSplash || onAuthPage) return pending ?? HomeRoute.path;
      return null;
  }
}

/// Trang hiện tại để quay lại sau, bỏ qua các trang không đáng nhớ.
String? _target(Uri uri) {
  final path = uri.path;
  if (path == HomeRoute.path ||
      path == SplashRoute.path ||
      path == LoginRoute.path ||
      path == RegisterRoute.path) {
    return null;
  }
  return uri.toString();
}

/// Chỉ chấp nhận đường dẫn nội bộ (chống open redirect qua deep link).
String? _safeTarget(String? value) {
  if (value == null || !value.startsWith('/') || value.startsWith('//')) {
    return null;
  }
  return _target(Uri.parse(value));
}
