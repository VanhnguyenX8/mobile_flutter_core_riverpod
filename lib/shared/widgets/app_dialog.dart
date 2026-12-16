import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';

/// Dialog chuẩn của app.
abstract final class AppDialog {
  /// Dialog xác nhận. Trả về `true` khi user bấm xác nhận, `false` khi
  /// bấm huỷ, `null` khi đóng bằng cách khác (bấm ra ngoài, back).
  static Future<bool?> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String? confirmLabel,
    String? cancelLabel,
    bool destructive = false,
  }) {
    final l10n = context.l10n;
    return showDialog<bool>(
      context: context,
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(cancelLabel ?? l10n.commonCancel),
            ),
            FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(
                      backgroundColor: scheme.error,
                      foregroundColor: scheme.onError,
                    )
                  : null,
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(confirmLabel ?? l10n.commonConfirm),
            ),
          ],
        );
      },
    );
  }

  /// Dialog thông báo với một nút OK.
  static Future<void> alert(
    BuildContext context, {
    required String title,
    required String message,
    String? buttonLabel,
  }) {
    final l10n = context.l10n;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(buttonLabel ?? l10n.commonOk),
          ),
        ],
      ),
    );
  }
}
