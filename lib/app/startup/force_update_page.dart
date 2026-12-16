import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/app/startup/app_update.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';
import 'package:mobile_flutter_core/shared/layout/responsive.dart';
import 'package:mobile_flutter_core/shared/widgets/app_button.dart';
import 'package:mobile_flutter_core/shared/widgets/app_snackbar.dart';
import 'package:url_launcher/url_launcher.dart';

/// Chặn app khi version hiện tại thấp hơn `min_app_version` (Remote Config).
/// Router redirect mọi trang về đây, nên không có nút quay lại.
class ForceUpdatePage extends ConsumerWidget {
  const new({super.key});

  Future<void> _openStore(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    final opened =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      AppSnackbar.show(
        context,
        message: context.l10n.errorGeneric,
        type: AppSnackbarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(appUpdateProvider);
    final l10n = context.l10n;
    final spacing = context.spacing;
    final url = status.updateUrl;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: MaxWidthBox(
            maxWidth: 480,
            child: Padding(
              padding: EdgeInsets.all(spacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.system_update_outlined,
                    size: spacing.xxxl * 2,
                    color: context.colorScheme.primary,
                  ),
                  SizedBox(height: spacing.lg),
                  Text(
                    l10n.updateTitle,
                    style: context.typography.headline,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.sm),
                  Text(
                    l10n.updateMessage(
                      status.currentVersion,
                      status.minimumVersion,
                    ),
                    style: context.typography.body,
                    textAlign: TextAlign.center,
                  ),
                  if (url != null) ...[
                    SizedBox(height: spacing.xl),
                    AppButton(
                      label: l10n.updateButton,
                      icon: Icons.open_in_new,
                      expand: true,
                      onPressed: () => _openStore(context, url),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
