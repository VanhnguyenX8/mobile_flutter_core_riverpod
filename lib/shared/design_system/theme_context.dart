import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/shared/design_system/tokens/app_colors.dart';
import 'package:mobile_flutter_core/shared/design_system/tokens/app_radii.dart';
import 'package:mobile_flutter_core/shared/design_system/tokens/app_spacing.dart';
import 'package:mobile_flutter_core/shared/design_system/tokens/app_typography.dart';

/// Truy cập nhanh design tokens: `context.spacing.lg`, `context.appColors`...
extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  AppColors get appColors => theme.extension<AppColors>() ?? AppColors.light;
  AppSpacing get spacing => theme.extension<AppSpacing>() ?? AppSpacing.regular;
  AppRadii get radii => theme.extension<AppRadii>() ?? AppRadii.regular;
  AppTypography get typography =>
      theme.extension<AppTypography>() ??
      AppTypography.fromTextTheme(theme.textTheme);
}
