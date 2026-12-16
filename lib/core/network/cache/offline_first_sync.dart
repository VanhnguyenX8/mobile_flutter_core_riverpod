import 'dart:async';

import 'package:mobile_flutter_core/core/database/daos/sync_metadata_dao.dart';
import 'package:mobile_flutter_core/core/error/failure_mapper.dart';
import 'package:mobile_flutter_core/core/error/result.dart';

/// L3 offline-first: Drift là single source of truth.
///
/// - UI **watch stream từ DB** (luôn có dữ liệu, kể cả khi offline).
/// - Network chỉ dùng để **sync vào DB**. [syncIfStale] gọi `fetch` khi dữ
///   liệu đã cũ hơn `maxAge` (hoặc khi `force`), rồi ghi `sync_metadata`.
/// - Các lời gọi sync trùng nhau cho cùng một key được gộp làm một.
///
/// ```dart
/// Stream<List<Product>> watchProducts() {
///   unawaited(_sync.syncIfStale('products', maxAge: 5.minutes, fetch: _pull));
///   return _dao.watchAll();
/// }
/// ```
class OfflineFirstSync {
  new(this._metadata, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final SyncMetadataDao _metadata;
  final DateTime Function() _clock;
  final _inFlight = <String, Future<Result<SyncOutcome>>>{};

  /// [fetch] tải dữ liệu từ mạng, ghi vào DB và trả về cursor cho lần sync
  /// sau (hoặc `null`).
  Future<Result<SyncOutcome>> syncIfStale(
    String resourceKey, {
    required Duration maxAge,
    required Future<String?> Function() fetch,
    bool force = false,
  }) {
    return _inFlight[resourceKey] ??=
        _run(
          resourceKey,
          maxAge: maxAge,
          fetch: fetch,
          force: force,
        ).whenComplete(() {
          // Block body: `remove` trả về chính future này, nếu return nó thì
          // whenComplete sẽ tự chờ chính nó (deadlock).
          unawaited(_inFlight.remove(resourceKey));
        });
  }

  Future<Result<SyncOutcome>> _run(
    String resourceKey, {
    required Duration maxAge,
    required Future<String?> Function() fetch,
    required bool force,
  }) {
    return guard(() async {
      final now = _clock();
      if (!force &&
          !await _metadata.isStale(resourceKey, maxAge: maxAge, now: now)) {
        return SyncOutcome.skippedFresh;
      }
      final cursor = await fetch();
      await _metadata.markSynced(resourceKey, syncedAt: now, cursor: cursor);
      return SyncOutcome.synced;
    });
  }

  /// `true` nếu [resourceKey] chưa từng sync hoặc đã cũ hơn [maxAge].
  Future<bool> isStale(String resourceKey, {required Duration maxAge}) =>
      _metadata.isStale(resourceKey, maxAge: maxAge, now: _clock());

  /// Cursor lưu từ lần sync gần nhất (cho phân trang dạng cursor).
  Future<String?> lastCursor(String resourceKey) async =>
      (await _metadata.find(resourceKey))?.cursor;

  /// Đánh dấu tài nguyên cần sync lại ở lần sau.
  Future<void> invalidate(String resourceKey) => _metadata.remove(resourceKey);

  Future<void> invalidatePrefix(String prefix) =>
      _metadata.removeByPrefix(prefix);
}

enum SyncOutcome { synced, skippedFresh }
