import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/io.dart';

/// Certificate pinning: chỉ chấp nhận leaf certificate có SHA-256 (của DER,
/// base64) nằm trong [pins].
///
/// Lấy pin của server:
/// ```bash
/// openssl s_client -connect api.example.com:443 -servername api.example.com \
///   </dev/null 2>/dev/null | openssl x509 -outform DER \
///   | openssl dgst -sha256 -binary | base64
/// ```
/// Luôn khai báo **ít nhất 2 pin** (cert hiện tại + cert dự phòng) để
/// không làm chết app khi server đổi cert.
IOHttpClientAdapter pinnedHttpClientAdapter(Set<String> pins) {
  if (pins.isEmpty) {
    throw ArgumentError.value(pins, 'pins', 'Must not be empty');
  }
  return IOHttpClientAdapter(
    createHttpClient: () =>
        HttpClient()..badCertificateCallback = (_, _, _) => false,
    validateCertificate: (certificate, host, port) =>
        isPinned(certificate?.der, pins),
  );
}

bool isPinned(List<int>? der, Set<String> pins) {
  if (der == null) return false;
  return pins.contains(base64.encode(sha256.convert(der).bytes));
}
