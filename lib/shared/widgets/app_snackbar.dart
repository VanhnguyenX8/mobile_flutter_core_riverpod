import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';

enum AppSnackbarType { info, success, error }

/// Snackbar chuẩn. Snackbar mới thay thế snackbar đang hiển thị.
abstract final class AppSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    AppSnackbarType type = AppSnackbarType.info,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final colors = context.appColors;
    final scheme = context.colorScheme;
    final (background, foreground, icon) = switch (type) {
      AppSnackbarType.info => (
        scheme.inverseSurface,
        scheme.onInverseSurface,
        Icons.info_outline,
      ),
      AppSnackbarType.success => (
        colors.success,
        colors.onSuccess,
        Icons.check_circle_outline,
      ),
      AppSnackbarType.error => (
        scheme.error,
        scheme.onError,
        Icons.error_outline,
      ),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: background,
          content: Row(
            children: [
              Icon(icon, color: foreground),
              SizedBox(width: context.spacing.md),
              Expanded(
                child: Text(message, style: TextStyle(color: foreground)),
              ),
            ],
          ),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: foreground,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }
}
