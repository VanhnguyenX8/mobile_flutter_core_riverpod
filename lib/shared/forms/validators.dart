import 'package:flutter/widgets.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';

/// Validator cho `TextFormField` / `AppTextField`, thông báo đã localize.
///
/// ```dart
/// validator: Validators.compose([
///   Validators.required(l10n),
///   Validators.email(l10n),
/// ]),
/// ```
abstract final class Validators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  /// Chạy lần lượt, trả về lỗi đầu tiên.
  static FormFieldValidator<String> compose(
    List<FormFieldValidator<String>> validators,
  ) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }

  static FormFieldValidator<String> required(AppLocalizations l10n) =>
      (value) => (value == null || value.trim().isEmpty)
      ? l10n.validationRequired
      : null;

  static FormFieldValidator<String> email(AppLocalizations l10n) =>
      (value) => value == null || value.isEmpty || _email.hasMatch(value.trim())
      ? null
      : l10n.validationEmail;

  static FormFieldValidator<String> minLength(AppLocalizations l10n, int min) =>
      (value) => value == null || value.isEmpty || value.length >= min
      ? null
      : l10n.validationMinLength(min);

  /// Số thực > 0 (giá tiền...). Bỏ qua khi rỗng (dùng kèm [required]).
  static FormFieldValidator<String> positiveNumber(AppLocalizations l10n) =>
      (value) {
        if (value == null || value.trim().isEmpty) return null;
        final number = double.tryParse(value.trim());
        return number != null && number > 0
            ? null
            : l10n.validationPositiveNumber;
      };

  /// Số nguyên >= 0 (tồn kho...). Bỏ qua khi rỗng.
  static FormFieldValidator<String> nonNegativeInt(AppLocalizations l10n) =>
      (value) {
        if (value == null || value.trim().isEmpty) return null;
        final number = int.tryParse(value.trim());
        return number != null && number >= 0
            ? null
            : l10n.validationNonNegativeInt;
      };

  /// Khớp với giá trị của field khác (ví dụ nhập lại mật khẩu).
  static FormFieldValidator<String> matches(
    AppLocalizations l10n,
    String Function() other,
  ) =>
      (value) => value == other() ? null : l10n.validationPasswordMismatch;
}
