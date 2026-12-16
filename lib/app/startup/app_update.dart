import 'package:meta/meta.dart';
import 'package:mobile_flutter_core/core/firebase/remote_config_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_update.g.dart';

/// Kết quả kiểm tra force update lúc khởi động.
@immutable
final class AppUpdateStatus {
  const new({
    required this.currentVersion,
    required this.minimumVersion,
    this.updateUrl,
  });

  factory fromRemoteConfig(
    RemoteConfigService config, {
    required String currentVersion,
  }) {
    final url = config.getString(RemoteConfigKeys.updateUrl).trim();
    return AppUpdateStatus(
      currentVersion: currentVersion,
      minimumVersion: config.getString(RemoteConfigKeys.minAppVersion),
      updateUrl: url.isEmpty ? null : url,
    );
  }

  /// Không chặn (mặc định, test).
  static const none = AppUpdateStatus(
    currentVersion: '0.0.0',
    minimumVersion: '0.0.0',
  );

  final String currentVersion;
  final String minimumVersion;

  /// Link store (từ Remote Config). `null` thì màn cập nhật không có nút mở.
  final String? updateUrl;

  bool get isRequired => isVersionOlder(currentVersion, minimumVersion);
}

/// `true` nếu [current] cũ hơn [minimum]. So sánh theo `major.minor.patch`,
/// bỏ qua hậu tố (`-dev`, `+5`). Chuỗi không hợp lệ được coi là `0`, nên
/// `min_app_version` cấu hình sai không chặn user.
bool isVersionOlder(String current, String minimum) {
  final a = _parse(current);
  final b = _parse(minimum);
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] < b[i];
  }
  return false;
}

List<int> _parse(String version) {
  final core = version.trim().split(RegExp('[-+]')).first;
  final parts = core.split('.');
  return [
    for (var i = 0; i < 3; i++)
      int.tryParse(parts.elementAtOrNull(i) ?? '') ?? 0,
  ];
}

/// Tính trong `bootstrap` (Remote Config + version của app) rồi override.
@Riverpod(keepAlive: true)
AppUpdateStatus appUpdate(Ref ref) => AppUpdateStatus.none;
