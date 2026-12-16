import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mobile_flutter_core/core/logging/app_logger.dart';
import 'package:mobile_flutter_core/core/network/network_providers.dart';
import 'package:mobile_flutter_core/core/notifications/notification_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker/talker.dart';

part 'push_token_registrar.g.dart';

/// Đồng bộ FCM token của máy với backend để server gửi push theo user.
///
/// Contract mặc định (sửa theo backend thật, xem docs/notifications.md):
/// - `POST /devices` body `{"token": "...", "platform": "android|ios"}`
/// - `DELETE /devices/{token}`
///
/// Mọi lỗi chỉ log: không có token thì app vẫn chạy, lần đăng nhập/refresh
/// token sau sẽ gửi lại.
class PushTokenRegistrar {
  new({required this._service, required this._dio, required this._talker});

  final NotificationService _service;
  final Dio _dio;
  final Talker _talker;
  StreamSubscription<String>? _refreshSub;
  String? _registeredToken;

  @visibleForTesting
  String? get registeredToken => _registeredToken;

  /// Gọi sau khi đăng nhập: gửi token hiện tại và theo dõi token mới.
  Future<void> register() async {
    if (!_service.pushAvailable) return;
    await _refreshSub?.cancel();
    _refreshSub = _service.onPushTokenRefresh.listen(
      (token) => unawaited(_send(token)),
    );
    final token = await _currentToken();
    if (token != null) await _send(token);
  }

  Future<String?> _currentToken() async {
    try {
      return await _service.getPushToken();
    } on Object catch (error, stack) {
      // iOS: APNs token có thể chưa sẵn sàng; onTokenRefresh sẽ báo sau.
      _talker.handle(error, stack, 'Push token not available yet');
      return null;
    }
  }

  /// Gọi khi user chủ động đăng xuất, trước khi xoá access token (request
  /// xoá cần còn đăng nhập). Sau đó huỷ token trên máy.
  Future<void> unregister() async {
    await _stopListening();
    if (!_service.pushAvailable) return;
    // Mở lại app thì chưa có `_registeredToken` trong bộ nhớ: hỏi lại FCM.
    final token = _registeredToken ?? await _currentToken();
    if (token != null) {
      try {
        await _dio.delete<void>('/devices/${Uri.encodeComponent(token)}');
      } on Object catch (error, stack) {
        _talker.handle(error, stack, 'Failed to unregister push token');
      }
    }
    await discardLocalToken();
  }

  /// Phiên hết hạn (không còn gọi được API): chỉ huỷ token trên máy để máy
  /// không nhận push của user cũ. Token cũ phía server sẽ bị FCM báo
  /// `UNREGISTERED` ở lần gửi tiếp theo.
  Future<void> discardLocalToken() async {
    await _stopListening();
    _registeredToken = null;
    if (!_service.pushAvailable) return;
    try {
      await _service.deletePushToken();
    } on Object catch (error, stack) {
      _talker.handle(error, stack, 'Failed to delete push token');
    }
  }

  Future<void> dispose() => _stopListening();

  Future<void> _send(String token) async {
    if (token == _registeredToken) return;
    try {
      await _dio.post<void>(
        '/devices',
        data: {'token': token, 'platform': defaultTargetPlatform.name},
      );
      _registeredToken = token;
      _talker.info('Push token registered');
    } on Object catch (error, stack) {
      _talker.handle(error, stack, 'Failed to register push token');
    }
  }

  Future<void> _stopListening() async {
    await _refreshSub?.cancel();
    _refreshSub = null;
  }
}

@Riverpod(keepAlive: true)
PushTokenRegistrar pushTokenRegistrar(Ref ref) {
  final registrar = PushTokenRegistrar(
    service: ref.watch(notificationServiceProvider),
    dio: ref.watch(dioProvider),
    talker: ref.watch(talkerProvider),
  );
  ref.onDispose(registrar.dispose);
  return registrar;
}
