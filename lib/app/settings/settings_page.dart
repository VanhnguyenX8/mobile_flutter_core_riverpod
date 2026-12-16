import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/app/settings/app_settings.dart';
import 'package:mobile_flutter_core/app/settings/notification_settings_section.dart';
import 'package:mobile_flutter_core/core/config/flavor_config.dart';
import 'package:mobile_flutter_core/features/auth/presentation/auth_session.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';
import 'package:mobile_flutter_core/shared/layout/responsive.dart';
import 'package:mobile_flutter_core/shared/widgets/app_button.dart';
import 'package:mobile_flutter_core/shared/widgets/app_dialog.dart';
import 'package:mobile_flutter_core/shared/widgets/app_network_image.dart';

/// Cài đặt: tài khoản, giao diện, ngôn ngữ, thông báo, môi trường, đăng xuất.
///
/// Nằm ở `app/` (không phải `features/`) vì ghép nhiều phần: settings của
/// app và phiên đăng nhập của feature auth.
class SettingsPage extends ConsumerWidget {
  const new({super.key});

  static const _avatarSize = 48.0;

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await AppDialog.confirm(
      context,
      title: l10n.authLogoutConfirmTitle,
      message: l10n.authLogoutConfirmMessage,
      confirmLabel: l10n.authLogout,
      destructive: true,
    );
    if (confirmed != true || !context.mounted) return;
    // Router tự chuyển về Login khi phiên kết thúc.
    await ref.read(authSessionProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(flavorConfigProvider);
    final settings = ref.watch(appSettingsControllerProvider);
    final controller = ref.read(appSettingsControllerProvider.notifier);
    final auth = ref.watch(authSessionProvider);
    final l10n = context.l10n;
    final spacing = context.spacing;
    final typography = context.typography;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: MaxWidthBox(
        maxWidth: 640,
        child: ListView(
          padding: EdgeInsets.all(spacing.lg),
          children: [
            if (auth case Authenticated(:final user)) ...[
              Text(l10n.settingsAccount, style: typography.bodyStrong),
              SizedBox(height: spacing.sm),
              Card(
                child: ListTile(
                  leading: AppNetworkImage(
                    url: user.avatarUrl,
                    width: _avatarSize,
                    height: _avatarSize,
                    borderRadius: BorderRadius.circular(context.radii.pill),
                  ),
                  title: Text(user.fullName),
                  subtitle: Text('@${user.username} · ${user.email}'),
                ),
              ),
              SizedBox(height: spacing.xl),
            ],
            Text(l10n.settingsTheme, style: typography.bodyStrong),
            SizedBox(height: spacing.sm),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l10n.settingsThemeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l10n.settingsThemeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l10n.settingsThemeDark),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => controller.setThemeMode(s.first),
            ),
            SizedBox(height: spacing.xl),
            Text(l10n.settingsLanguage, style: typography.bodyStrong),
            SizedBox(height: spacing.sm),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: '',
                  label: Text(l10n.settingsLanguageSystem),
                ),
                const ButtonSegment(value: 'vi', label: Text('Tiếng Việt')),
                const ButtonSegment(value: 'en', label: Text('English')),
              ],
              selected: {settings.locale?.languageCode ?? ''},
              onSelectionChanged: (s) => controller.setLocale(
                s.first.isEmpty ? null : Locale(s.first),
              ),
            ),
            SizedBox(height: spacing.xl),
            const NotificationSettingsSection(),
            SizedBox(height: spacing.xl),
            Text(
              l10n.settingsEnvironment(config.flavor.name),
              style: typography.bodyStrong,
            ),
            SizedBox(height: spacing.xs),
            Text(config.env.apiBaseUrl, style: typography.caption),
            if (auth is Authenticated) ...[
              SizedBox(height: spacing.xxl),
              AppButton(
                label: l10n.authLogout,
                icon: Icons.logout,
                variant: AppButtonVariant.outlined,
                expand: true,
                onPressed: () => _logout(context, ref),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
