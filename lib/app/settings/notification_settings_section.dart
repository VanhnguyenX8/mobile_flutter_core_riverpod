import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/core/config/flavor_config.dart';
import 'package:mobile_flutter_core/core/notifications/notification_payload.dart';
import 'package:mobile_flutter_core/core/notifications/notification_service.dart';
import 'package:mobile_flutter_core/core/notifications/notification_topics.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';
import 'package:mobile_flutter_core/shared/widgets/app_snackbar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_settings_section.g.dart';

/// Trạng thái quyền thông báo, đọc lại mỗi lần mở Cài đặt.
@riverpod
Future<NotificationAuthorization> notificationAuthorization(Ref ref) =>
    ref.watch(notificationServiceProvider).authorization();

/// Mục "Thông báo" trong Cài đặt: quyền, topic, và (ngoài prod) nút gửi
/// nhắc nhở thử để kiểm tra local notification + deep link.
class NotificationSettingsSection extends ConsumerWidget {
  const new({super.key});

  static const _testReminderId = 9001;
  static const _testReminderDelay = Duration(seconds: 10);

  Future<void> _enable(WidgetRef ref, NotificationAuthorization status) async {
    final service = ref.read(notificationServiceProvider);
    if (status == NotificationAuthorization.denied) {
      await service.openSystemSettings();
    } else {
      await service.requestPermission();
    }
    ref.invalidate(notificationAuthorizationProvider);
  }

  Future<void> _scheduleTestReminder(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = context.l10n;
    await ref
        .read(notificationServiceProvider)
        .scheduleReminder(
          id: _testReminderId,
          title: l10n.notificationsTestTitle,
          body: l10n.notificationsTestBody,
          at: DateTime.now().add(_testReminderDelay),
          // Bấm vào nhắc nhở mở lại màn Cài đặt (kiểm tra deep link).
          payload: const NotificationPayload(type: 'route', route: '/settings'),
        );
    if (context.mounted) {
      AppSnackbar.show(
        context,
        message: l10n.notificationsTestReminderScheduled,
        type: AppSnackbarType.success,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final service = ref.watch(notificationServiceProvider);
    final status = ref.watch(notificationAuthorizationProvider).value;
    final topics = ref.watch(notificationTopicsProvider).value;
    final production = ref.watch(flavorConfigProvider).flavor.isProduction;
    final enabled =
        status == NotificationAuthorization.authorized ||
        status == NotificationAuthorization.provisional;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.notificationsSection, style: context.typography.bodyStrong),
        SizedBox(height: spacing.sm),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  enabled
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                ),
                title: Text(_statusLabel(l10n, status)),
                trailing:
                    status == null ||
                        status == NotificationAuthorization.authorized
                    ? null
                    : TextButton(
                        onPressed: () => _enable(ref, status),
                        child: Text(
                          status == NotificationAuthorization.denied
                              ? l10n.notificationsOpenSettings
                              : l10n.notificationsEnable,
                        ),
                      ),
              ),
              if (!service.pushAvailable)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.notificationsTopicsUnavailable),
                )
              else
                for (final topic in NotificationTopic.values)
                  SwitchListTile(
                    title: Text(_topicLabel(l10n, topic)),
                    value: topics?.contains(topic) ?? false,
                    onChanged: topics == null || !enabled
                        ? null
                        : (value) => ref
                              .read(notificationTopicsProvider.notifier)
                              .setEnabled(topic, enabled: value),
                  ),
              if (!production)
                ListTile(
                  leading: const Icon(Icons.alarm_add_outlined),
                  title: Text(l10n.notificationsTestReminder),
                  enabled: enabled,
                  onTap: () => _scheduleTestReminder(context, ref),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static String _statusLabel(
    AppLocalizations l10n,
    NotificationAuthorization? status,
  ) => switch (status) {
    NotificationAuthorization.authorized => l10n.notificationsStatusAuthorized,
    NotificationAuthorization.provisional =>
      l10n.notificationsStatusProvisional,
    NotificationAuthorization.denied => l10n.notificationsStatusDenied,
    NotificationAuthorization.notDetermined ||
    null => l10n.notificationsStatusNotDetermined,
  };

  static String _topicLabel(AppLocalizations l10n, NotificationTopic topic) =>
      switch (topic) {
        NotificationTopic.productUpdates =>
          l10n.notificationsTopicProductUpdates,
        NotificationTopic.promotions => l10n.notificationsTopicPromotions,
      };
}
