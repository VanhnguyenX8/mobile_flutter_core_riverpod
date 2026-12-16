import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker/talker.dart';

part 'analytics_service.g.dart';

/// Analytics, bọc sau interface để đổi provider (Firebase, Mixpanel...)
/// mà không sửa feature.
abstract interface class AnalyticsService {
  Future<void> logEvent(String name, {Map<String, Object>? parameters});

  Future<void> logScreenView(String screenName);

  Future<void> setUserId(String? id);
}

class FirebaseAnalyticsService implements AnalyticsService {
  new(this._analytics);

  final FirebaseAnalytics _analytics;

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) =>
      _analytics.logEvent(name: name, parameters: parameters);

  @override
  Future<void> logScreenView(String screenName) =>
      _analytics.logScreenView(screenName: screenName);

  @override
  Future<void> setUserId(String? id) => _analytics.setUserId(id: id);
}

/// Chỉ ghi log, dùng khi Firebase chưa cấu hình và trong test.
class LogAnalyticsService implements AnalyticsService {
  new(this._talker);

  final Talker? _talker;

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async =>
      _talker?.debug('[analytics] $name ${parameters ?? {}}');

  @override
  Future<void> logScreenView(String screenName) async =>
      _talker?.debug('[analytics] screen_view $screenName');

  @override
  Future<void> setUserId(String? id) async =>
      _talker?.debug('[analytics] user_id ${id ?? '-'}');
}

/// Tự log `screen_view` khi điều hướng. Gắn vào `GoRouter(observers: ...)`.
///
/// go_router đặt tên page bằng path pattern của route (ví dụ
/// `products/:id`), nên tên màn hình không chứa id cụ thể.
class AnalyticsRouteObserver extends NavigatorObserver {
  new(this._analytics);

  final AnalyticsService _analytics;

  void _log(Route<dynamic>? route) {
    if (route is! PageRoute<dynamic>) return;
    final name = route.settings.name;
    if (name == null || name.isEmpty) return;
    unawaited(_analytics.logScreenView(name.startsWith('/') ? name : '/$name'));
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _log(newRoute);

  /// Quay lại màn trước: màn đó lại hiển thị.
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _log(previousRoute);
}

/// Override trong `bootstrap` theo trạng thái Firebase.
@Riverpod(keepAlive: true)
AnalyticsService analyticsService(Ref ref) => LogAnalyticsService(null);
