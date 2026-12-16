import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeHandler = Future<ResponseBody> Function(RequestOptions options);

/// [HttpClientAdapter] giả: trả response do test quyết định và đếm số lần
/// request thật sự "ra mạng".
class FakeHttpAdapter implements HttpClientAdapter {
  new(this.handler);

  FakeHandler handler;
  final requests = <RequestOptions>[];

  int get calls => requests.length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(
  Object? body, {
  int status = 200,
  Map<String, List<String>> headers = const {},
}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
      ...headers,
    },
  );
}

Future<ResponseBody> offline(RequestOptions options) async {
  throw DioException.connectionError(
    requestOptions: options,
    reason: 'offline',
  );
}
