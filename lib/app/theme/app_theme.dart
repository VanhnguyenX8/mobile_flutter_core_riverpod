import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/shared/design_system/tokens/app_colors.dart';
import 'package:mobile_flutter_core/shared/design_system/tokens/app_radii.dart';
import 'package:mobile_flutter_core/shared/design_system/tokens/app_spacing.dart';
import 'package:mobile_flutter_core/shared/design_system/tokens/app_typography.dart';

/// Material 3 theme cho light/dark, gắn đầy đủ design tokens.
/// Đổi thương hiệu: sửa [_seed] và bảng màu trong [AppColors].
abstract final class AppTheme {
  static const _seed = Color(0xFF3F51B5);

  static ThemeData light() => _build(Brightness.light, AppColors.light);

  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors appColors) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    const spacing = AppSpacing.regular;
    const radii = AppRadii.regular;
    final base = ThemeData(colorScheme: scheme, brightness: brightness);
    final typography = AppTypography.fromTextTheme(base.textTheme);

    final buttonShape = RoundedRectangleBorder(borderRadius: radii.mdAll);
    final buttonPadding = EdgeInsets.symmetric(
      horizontal: spacing.xl,
      vertical: spacing.md,
    );

    return base.copyWith(
      extensions: [appColors, spacing, radii, typography],
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: typography.title.copyWith(color: scheme.onSurface),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: buttonShape,
          padding: buttonPadding,
          textStyle: typography.label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: buttonShape,
          padding: buttonPadding,
          textStyle: typography.label,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: buttonShape,
          textStyle: typography.label,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        contentPadding: EdgeInsets.symmetric(
          horizontal: spacing.lg,
          vertical: spacing.md,
        ),
        border: OutlineInputBorder(borderRadius: radii.mdAll),
        enabledBorder: OutlineInputBorder(
          borderRadius: radii.mdAll,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: radii.lgAll),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: radii.xlAll),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: radii.mdAll),
      ),
    );
  }
}
