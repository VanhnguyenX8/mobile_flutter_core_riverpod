import 'package:mobile_flutter_core/app/router/routes.dart';
import 'package:mobile_flutter_core/core/notifications/notification_payload.dart';

/// Loại notification backend gửi trong `data.type`.
abstract final class NotificationTypes {
  /// `{"type": "product", "id": "42"}` → chi tiết sản phẩm.
  static const product = 'product';

  /// `{"type": "route", "route": "/settings"}` → đường dẫn nội bộ bất kỳ.
  static const route = 'route';
}

/// Đích điều hướng của một notification, `null` nếu không mở trang nào.
///
/// Typed route được ưu tiên. `route` tự do chỉ nhận đường dẫn nội bộ (chống
/// mở link ngoài qua payload). Trang cần đăng nhập vẫn qua redirect của
/// router: chưa đăng nhập thì sang Login rồi quay lại đúng trang.
String? notificationLocation(NotificationPayload payload) {
  switch (payload.type) {
    case NotificationTypes.product:
      final id = int.tryParse(payload.params['id'] ?? '');
      if (id != null) return ProductDetailRoute(id: id).location;
  }
  return _internalPath(payload.route);
}

String? _internalPath(String? route) {
  if (route == null || !route.startsWith('/') || route.startsWith('//')) {
    return null;
  }
  final uri = Uri.tryParse(route);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
  return uri.toString();
}
