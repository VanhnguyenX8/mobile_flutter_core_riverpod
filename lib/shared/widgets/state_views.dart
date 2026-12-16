import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';
import 'package:mobile_flutter_core/shared/widgets/app_button.dart';

const _stateIconSize = 56.0;

/// Hiển thị khi đang tải.
class LoadingView extends StatelessWidget {
  const new({this.message, super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            SizedBox(height: context.spacing.lg),
            Text(message!, style: context.typography.body),
          ],
        ],
      ),
    );
  }
}

/// Hiển thị lỗi kèm nút thử lại.
class ErrorView extends StatelessWidget {
  const new({required this.message, this.onRetry, this.title, super.key});

  final String message;
  final String? title;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _StateLayout(
      icon: Icons.error_outline,
      iconColor: context.colorScheme.error,
      title: title ?? l10n.errorTitle,
      message: message,
      action: onRetry == null
          ? null
          : AppButton(
              label: l10n.commonRetry,
              icon: Icons.refresh,
              variant: AppButtonVariant.tonal,
              onPressed: onRetry,
            ),
    );
  }
}

/// Hiển thị khi không có dữ liệu.
class EmptyView extends StatelessWidget {
  const new({
    this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.action,
    super.key,
  });

  final String? title;
  final String? message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _StateLayout(
      icon: icon,
      iconColor: context.colorScheme.outline,
      title: title ?? l10n.emptyTitle,
      message: message ?? l10n.emptyMessage,
      action: action,
    );
  }
}

class _StateLayout extends StatelessWidget {
  const new({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.action,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final typography = context.typography;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: _stateIconSize, color: iconColor),
            SizedBox(height: spacing.lg),
            Text(title, style: typography.title, textAlign: TextAlign.center),
            SizedBox(height: spacing.sm),
            Text(
              message,
              style: typography.body.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[SizedBox(height: spacing.xl), action!],
          ],
        ),
      ),
    );
  }
}
