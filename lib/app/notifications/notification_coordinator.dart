import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/app/notifications/notification_permission.dart';
import 'package:mobile_flutter_core/app/notifications/notification_router.dart';
import 'package:mobile_flutter_core/core/logging/app_logger.dart';
import 'package:mobile_flutter_core/core/notifications/notification_payload.dart';
import 'package:mobile_flutter_core/core/notifications/notification_service.dart';
import 'package:mobile_flutter_core/core/storage/key_value_store.dart';
import 'package:mobile_flutter_core/features/auth/presentation/auth_session.dart';

/// Nối notification với UI:
/// - Tap notification (app đang chạy) → điều hướng ngay.
/// - Notification đã mở app từ terminated → điều hướng sau frame đầu tiên,
///   khi router đã sẵn sàng. Chưa đăng nhập thì redirect sang Login rồi quay
///   lại đúng trang.
/// - Sau khi đăng nhập → luồng xin quyền thông báo.
///
/// Đặt trong `MaterialApp.builder`, nên dialog dùng context của navigator
/// của router (context của builder nằm trên Navigator).
class NotificationCoordinator extends ConsumerStatefulWidget {
  const new({required this.router, required this.child, super.key});

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<NotificationCoordinator> createState() =>
      _NotificationCoordinatorState();
}

class _NotificationCoordinatorState
    extends ConsumerState<NotificationCoordinator> {
  StreamSubscription<NotificationPayload>? _taps;
  bool _permissionFlowStarted = false;

  @override
  void initState() {
    super.initState();
    final service = ref.read(notificationServiceProvider);
    _taps = service.taps.listen(_open);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final launch = service.takeLaunchPayload();
      if (launch != null) _open(launch);
    });
  }

  @override
  void dispose() {
    unawaited(_taps?.cancel());
    super.dispose();
  }

  void _open(NotificationPayload payload) {
    final location = notificationLocation(payload);
    ref.read(talkerProvider).info('Notification tap → ${location ?? '-'}');
    if (location != null && mounted) widget.router.go(location);
  }

  Future<void> _askPermission() async {
    final navigatorContext =
        widget.router.routerDelegate.navigatorKey.currentContext;
    if (navigatorContext == null) return;
    try {
      await maybeAskNotificationPermission(
        context: navigatorContext,
        service: ref.read(notificationServiceProvider),
        preferences: ref.read(keyValueStoreProvider),
      );
    } on Object catch (error, stack) {
      ref.read(talkerProvider).handle(error, stack, 'Permission flow failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authSessionProvider, (_, next) {
      if (next is! Authenticated || _permissionFlowStarted) return;
      _permissionFlowStarted = true;
      // Đợi router chuyển khỏi Login rồi mới hỏi.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_askPermission()),
      );
    });
    return widget.child;
  }
}
