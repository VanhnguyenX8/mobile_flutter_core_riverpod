import 'dart:async';

import 'package:mobile_flutter_core/core/firebase/analytics_service.dart';
import 'package:mobile_flutter_core/core/firebase/crash_reporter.dart';
import 'package:mobile_flutter_core/core/notifications/notification_topics.dart';
import 'package:mobile_flutter_core/core/notifications/push_token_registrar.dart';
import 'package:mobile_flutter_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile_flutter_core/features/auth/presentation/auth_session.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_effects.g.dart';

/// Việc chạy theo phiên đăng nhập, ngoài UI:
/// - Đăng nhập: gắn user id cho Crashlytics/Analytics, đăng ký push token,
///   subscribe lại topic.
/// - Kết thúc phiên: bỏ user id. Hết phiên ngoài ý muốn thì huỷ push token
///   trên máy (đăng xuất chủ động đã huỷ trong `AuthSession.logout`).
///
/// `App` watch provider này để nó sống suốt vòng đời app.
@Riverpod(keepAlive: true)
void sessionEffects(Ref ref) {
  ref.listen(authSessionProvider, (previous, next) {
    final crash = ref.read(crashReporterProvider);
    final analytics = ref.read(analyticsServiceProvider);
    switch (next) {
      case Authenticated(:final user):
        final wasSameUser = switch (previous) {
          Authenticated(user: final old) => old.id == user.id,
          _ => false,
        };
        // revalidate() phát lại Authenticated với cùng user: bỏ qua.
        if (wasSameUser) return;
        unawaited(crash.setUserId(user.id));
        unawaited(analytics.setUserId(user.id));
        unawaited(ref.read(pushTokenRegistrarProvider).register());
        unawaited(ref.read(notificationTopicsProvider.notifier).sync());
      case Unauthenticated(:final reason):
        unawaited(crash.setUserId(null));
        unawaited(analytics.setUserId(null));
        // Preferences (gồm lựa chọn topic) đã bị SessionManager xoá.
        ref.invalidate(notificationTopicsProvider);
        if (reason == SessionEndReason.expired) {
          unawaited(ref.read(pushTokenRegistrarProvider).discardLocalToken());
        }
      case AuthUnknown():
        break;
    }
  }, fireImmediately: true);
}
