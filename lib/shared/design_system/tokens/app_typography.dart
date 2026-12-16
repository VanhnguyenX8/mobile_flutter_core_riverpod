import 'package:material_ui/material_ui.dart';

/// Kiểu chữ theo ngữ nghĩa, dựng từ [TextTheme] của Material 3 để màu chữ
/// tự đổi theo light/dark. Widget dùng `context.typography.title` thay vì
/// tự tạo `TextStyle(fontSize: ...)`.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const new({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.bodyStrong,
    required this.label,
    required this.caption,
  });

  factory fromTextTheme(TextTheme t) {
    return AppTypography(
      display: t.displaySmall!,
      headline: t.headlineSmall!,
      title: t.titleMedium!.copyWith(fontWeight: FontWeight.w600),
      body: t.bodyMedium!,
      bodyStrong: t.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
      label: t.labelLarge!,
      caption: t.bodySmall!,
    );
  }

  final TextStyle display;
  final TextStyle headline;
  final TextStyle title;
  final TextStyle body;
  final TextStyle bodyStrong;
  final TextStyle label;
  final TextStyle caption;

  @override
  AppTypography copyWith({
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? bodyStrong,
    TextStyle? label,
    TextStyle? caption,
  }) {
    return AppTypography(
      display: display ?? this.display,
      headline: headline ?? this.headline,
      title: title ?? this.title,
      body: body ?? this.body,
      bodyStrong: bodyStrong ?? this.bodyStrong,
      label: label ?? this.label,
      caption: caption ?? this.caption,
    );
  }

  @override
  AppTypography lerp(AppTypography? other, double t) {
    if (other == null) return this;
    return AppTypography(
      display: TextStyle.lerp(display, other.display, t)!,
      headline: TextStyle.lerp(headline, other.headline, t)!,
      title: TextStyle.lerp(title, other.title, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      bodyStrong: TextStyle.lerp(bodyStrong, other.bodyStrong, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
    );
  }
}
