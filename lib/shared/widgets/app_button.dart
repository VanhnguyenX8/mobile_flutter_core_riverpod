import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';

enum AppButtonVariant { filled, tonal, outlined, text }

/// Nút chuẩn của app. Khi [isLoading], nút bị khoá và hiện spinner, để
/// tránh double-submit.
class AppButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;

  /// Chiếm hết chiều ngang của parent.
  final bool expand;

  static const _spinnerSize = 18.0;
  static const _spinnerStroke = 2.0;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final child = _ButtonContent(
      label: label,
      icon: icon,
      isLoading: isLoading,
      gap: context.spacing.sm,
    );

    final button = switch (variant) {
      AppButtonVariant.filled => FilledButton(
        onPressed: effectiveOnPressed,
        child: child,
      ),
      AppButtonVariant.tonal => FilledButton.tonal(
        onPressed: effectiveOnPressed,
        child: child,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: effectiveOnPressed,
        child: child,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: effectiveOnPressed,
        child: child,
      ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class _ButtonContent extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.gap,
  });

  final String label;
  final IconData? icon;
  final bool isLoading;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final leading = isLoading
        ? const SizedBox.square(
            dimension: AppButton._spinnerSize,
            child: CircularProgressIndicator(
              strokeWidth: AppButton._spinnerStroke,
            ),
          )
        : (icon == null ? null : Icon(icon, size: AppButton._spinnerSize));

    if (leading == null) return Text(label);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        leading,
        SizedBox(width: gap),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
