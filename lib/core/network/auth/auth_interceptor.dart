import 'dart:async';

import 'package:dio/dio.dart';
import 'package:mobile_flutter_core/core/error/app_exception.dart';
import 'package:mobile_flutter_core/core/network/auth/auth_tokens.dart';
import 'package:mobile_flutter_core/core/network/auth/token_refresher.dart';
import 'package:mobile_flutter_core/core/network/auth/token_storage.dart';

/// Extra key để bỏ qua việc gắn token (endpoint public như login/register).
const skipAuthExtraKey = 'auth.skip';
const _retriedExtraKey = 'auth.retried';

/// 1. Gắn `Authorization: Bearer <access>` vào mọi request.
/// 2. Gặp 401: refresh token rồi gửi lại request.
///    Nhiều request cùng 401 chỉ dẫn tới **một** lần refresh: request đầu tạo
///    `_refreshing` future, các request sau `await` chính future đó (lock).
/// 3. Refresh bị backend từ chối: xoá token, gọi `onSessionExpired` (logout,
///    xoá cache, về màn Login) và trả lỗi [UnauthorizedException].
///    Refresh lỗi do mạng: giữ phiên, chỉ fail request hiện tại.
class AuthInterceptor extends Interceptor {
  new({
    required this._dio,
    required this._tokens,
    required this._refresher,
    required this._onSessionExpired,
  });

  final Dio _dio;
  final TokenStorage _tokens;
  final TokenRefresher _refresher;
  final Future<void> Function() _onSessionExpired;

  Future<_RefreshResult>? _refreshing;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthExtraKey] != true) {
      final tokens = await _tokens.read();
      if (tokens != null) _setBearer(options, tokens.accessToken);
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        request.extra[skipAuthExtraKey] == true ||
        request.extra[_retriedExtraKey] == true) {
      handler.next(err);
      return;
    }

    final current = await _tokens.read();
    if (current == null) {
      handler.next(err);
      return;
    }

    // Token đã được request khác refresh trong lúc request này chạy:
    // chỉ cần gửi lại với token mới.
    final usedToken = _bearerOf(request);
    final result = usedToken != null && usedToken != current.accessToken
        ? _Refreshed(current)
        : await (_refreshing ??= _refresh(current)
              .whenComplete(() => _refreshing = null));

    switch (result) {
      case _Expired():
        handler.reject(
          err.copyWith(error: const UnauthorizedException('Session expired')),
        );
      case _Failed():
        handler.next(err);
      case _Refreshed(:final tokens):
        try {
          final retry = request.copyWith(
            extra: {...request.extra, _retriedExtraKey: true},
          );
          _setBearer(retry, tokens.accessToken);
          handler.resolve(await _dio.fetch<dynamic>(retry));
        } on DioException catch (e) {
          handler.next(e);
        }
    }
  }

  Future<_RefreshResult> _refresh(AuthTokens current) async {
    try {
      final tokens = await _refresher.refresh(current.refreshToken);
      await _tokens.save(tokens);
      return _Refreshed(tokens);
    } on UnauthorizedException {
      await _tokens.clear();
      await _onSessionExpired();
      return const _Expired();
    } on Object {
      return const _Failed();
    }
  }

  static void _setBearer(RequestOptions options, String token) {
    options.headers['Authorization'] = 'Bearer $token';
  }

  static String? _bearerOf(RequestOptions options) {
    final header = options.headers['Authorization'];
    if (header is String && header.startsWith('Bearer ')) {
      return header.substring('Bearer '.length);
    }
    return null;
  }
}

sealed class _RefreshResult {
  const new();
}

final class _Refreshed extends _RefreshResult {
  const new(this.tokens);
  final AuthTokens tokens;
}

final class _Expired extends _RefreshResult {
  const new();
}

final class _Failed extends _RefreshResult {
  const new();
}
