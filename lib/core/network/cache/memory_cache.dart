import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

/// L1 memory cache cho provider autoDispose.
extension CacheForRef on Ref {
  /// Giữ state thêm [duration] sau khi không còn ai listen, để quay lại màn
  /// hình không phải tải lại.
  ///
  /// ```dart
  /// @riverpod
  /// Future<Product> productDetail(Ref ref, String id) async {
  ///   ref.cacheFor(const Duration(minutes: 5));
  ///   return ref.watch(productRepositoryProvider).getById(id);
  /// }
  /// ```
  ///
  /// Mỗi lần provider rebuild (ví dụ `ref.invalidate`), TTL tính lại từ đầu.
  void cacheFor(Duration duration) {
    final link = keepAlive();
    final timer = Timer(duration, link.close);
    onDispose(timer.cancel);
  }
}
