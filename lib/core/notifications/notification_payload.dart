import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_payload.freezed.dart';

/// Dữ liệu điều hướng đi kèm một notification (push hoặc local).
///
/// Backend gửi trong `data` của FCM message, ví dụ:
/// ```json
/// {"type": "product", "id": "42"}
/// {"type": "route", "route": "/settings"}
/// ```
/// Mọi key khác `type`/`route` được gom vào `params`. App map payload sang
/// typed route ở `app/notifications/notification_router.dart`.
@freezed
abstract class NotificationPayload with _$NotificationPayload {
  const factory({
    @Default(NotificationPayload.defaultType) String type,

    /// Đường dẫn nội bộ (bắt đầu bằng `/`), dùng khi `type` không có mapping
    /// riêng.
    String? route,
    @Default(<String, String>{}) Map<String, String> params,
  }) = _NotificationPayload;

  const new _();

  /// Từ `RemoteMessage.data` của FCM (mọi value là chuỗi).
  factory fromRemoteData(Map<String, dynamic> data) {
    return NotificationPayload(
      type: _nonEmpty(data['type']) ?? defaultType,
      route: _nonEmpty(data['route']),
      params: {
        for (final MapEntry(:key, :value) in data.entries)
          if (key != 'type' && key != 'route' && value != null) key: '$value',
      },
    );
  }

  static const defaultType = 'default';

  /// Giải mã chuỗi lưu trong local notification ([encode]). Payload hỏng
  /// hoặc sai kiểu trả `null`, không ném lỗi.
  static NotificationPayload? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (json is! Map<String, dynamic>) return null;
    final params = json['params'];
    return NotificationPayload(
      type: _nonEmpty(json['type']) ?? defaultType,
      route: _nonEmpty(json['route']),
      params: params is Map
          ? {
              for (final MapEntry(:key, :value) in params.entries)
                if (value != null) '$key': '$value',
            }
          : const {},
    );
  }

  /// Mã hoá để gắn vào local notification (`payload` là `String`).
  String encode() => jsonEncode({
    'type': type,
    if (route != null) 'route': route,
    if (params.isNotEmpty) 'params': params,
  });

  static String? _nonEmpty(Object? value) =>
      value is String && value.isNotEmpty ? value : null;
}
