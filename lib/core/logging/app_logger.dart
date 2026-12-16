import 'package:mobile_flutter_core/core/config/flavor_config.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker/talker.dart';
import 'package:talker_riverpod_logger/talker_riverpod_logger.dart';

part 'app_logger.g.dart';

/// Tạo [Talker] dùng chung cho cả app, cấu hình theo flavor:
/// - dev/staging: log mọi level ra console, giữ history để xem trong app.
/// - prod: chỉ giữ warning trở lên, không in ra console.
///
/// Phase 4 gắn thêm một `TalkerObserver` để đẩy error lên Crashlytics.
Talker createAppTalker(FlavorConfig config, {TalkerObserver? observer}) {
  final isProd = config.flavor.isProduction;
  return Talker(
    settings: TalkerSettings(
      useConsoleLogs: !isProd,
      maxHistoryItems: isProd ? 200 : 1000,
    ),
    logger: TalkerLogger(
      settings: TalkerLoggerSettings(
        level: isProd ? LogLevel.warning : LogLevel.verbose,
      ),
    ),
    observer: observer,
  );
}

/// Observer log vòng đời provider. Chỉ bật ở flavor không phải prod.
TalkerRiverpodObserver createRiverpodLogger(
  Talker talker,
  FlavorConfig config,
) {
  return TalkerRiverpodObserver(
    talker: talker,
    settings: TalkerRiverpodLoggerSettings(
      enabled: !config.flavor.isProduction,
      printStateFullData: false,
    ),
  );
}

/// Talker được tạo trong `bootstrap()` (trước cả ProviderContainer, để log
/// được lỗi khởi động) rồi override vào đây.
@Riverpod(keepAlive: true)
Talker talker(Ref ref) =>
    throw StateError('talkerProvider chưa được override trong bootstrap().');
