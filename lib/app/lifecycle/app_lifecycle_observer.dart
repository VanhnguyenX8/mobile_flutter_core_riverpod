import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/features/auth/presentation/auth_session.dart';

/// Việc chạy khi app quay lại foreground:
/// - Kiểm tra phiên với server: access token hết hạn thì AuthInterceptor
///   tự refresh, refresh bị từ chối thì router về Login.
///
/// Đồng bộ dữ liệu của từng màn hình do màn đó tự làm (ví dụ danh sách
/// products làm mới nếu dữ liệu đã cũ).
///
/// Android gọi resume cả khi đóng dialog hệ thống (xin quyền...), nên chỉ
/// chạy lại sau ít nhất [minInterval].
class AppLifecycleObserver extends ConsumerStatefulWidget {
  const new({
    required this.child,
    this.minInterval = const Duration(minutes: 1),
    super.key,
  });

  final Widget child;
  final Duration minInterval;

  @override
  ConsumerState<AppLifecycleObserver> createState() =>
      _AppLifecycleObserverState();
}

class _AppLifecycleObserverState extends ConsumerState<AppLifecycleObserver> {
  late final AppLifecycleListener _listener;
  DateTime? _lastRun;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onResume: _onResume);
  }

  void _onResume() {
    final now = DateTime.now();
    final last = _lastRun;
    if (last != null && now.difference(last) < widget.minInterval) return;
    _lastRun = now;
    unawaited(ref.read(authSessionProvider.notifier).revalidate());
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
