import 'package:material_ui/material_ui.dart';

/// Màu ngữ nghĩa bổ sung cho [ColorScheme] (Material không có sẵn
/// success/warning/info). Màu chính lấy từ `Theme.of(context).colorScheme`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const new({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
  });

  static const light = AppColors(
    success: Color(0xFF1B7F3B),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFC8F2D2),
    warning: Color(0xFF8A5A00),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFDEA6),
    info: Color(0xFF0B61A4),
    onInfo: Color(0xFFFFFFFF),
    infoContainer: Color(0xFFD1E4FF),
  );

  static const dark = AppColors(
    success: Color(0xFF8DD8A0),
    onSuccess: Color(0xFF00391A),
    successContainer: Color(0xFF00522A),
    warning: Color(0xFFFFBA3D),
    onWarning: Color(0xFF482F00),
    warningContainer: Color(0xFF684500),
    info: Color(0xFF9FCAFF),
    onInfo: Color(0xFF003259),
    infoContainer: Color(0xFF00497F),
  );

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
  }) {
    return AppColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
    );
  }
}
