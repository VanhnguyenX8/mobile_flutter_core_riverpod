import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/core/notifications/notification_service.dart';
import 'package:mobile_flutter_core/core/storage/key_value_store.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/widgets/app_dialog.dart';

/// Luồng xin quyền thông báo, chạy một lần sau khi đăng nhập:
///
/// - Đã có quyền (hoặc đã từ chối): không làm gì.
/// - iOS/macOS: xin quyền provisional, không có popup. Thông báo vào
///   Notification Center im lặng, user tự nâng cấp lên quyền đầy đủ.
/// - Android 13+: giải thích lý do bằng dialog của app trước, user đồng ý
///   mới hiện popup POST_NOTIFICATIONS của hệ thống.
Future<void> maybeAskNotificationPermission({
  required BuildContext context,
  required NotificationService service,
  required KeyValueStore preferences,
}) async {
  final status = await service.authorization();
  if (status != NotificationAuthorization.notDetermined) return;

  final platform = defaultTargetPlatform;
  if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
    await service.requestPermission(provisional: true);
    return;
  }

  if (await preferences.getBool(PreferenceKeys.notificationRationaleShown) ??
      false) {
    return;
  }
  if (!context.mounted) return;
  final l10n = context.l10n;
  final accepted = await AppDialog.confirm(
    context,
    title: l10n.notificationsPermissionTitle,
    message: l10n.notificationsPermissionMessage,
    confirmLabel: l10n.notificationsPermissionAllow,
    cancelLabel: l10n.notificationsPermissionLater,
  );
  await preferences.setBool(
    PreferenceKeys.notificationRationaleShown,
    value: true,
  );
  if (accepted ?? false) await service.requestPermission();
}
