import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'network_status.g.dart';

enum NetworkStatus { online, offline }

/// Trạng thái mạng *thực sự* (có truy cập được internet), không chỉ là
/// "đang bật Wi-Fi".
abstract interface class NetworkStatusService {
  Stream<NetworkStatus> watch();
  Future<bool> isOnline();
}

/// - `connectivity_plus` báo ngay khi đổi/mất kết nối (trigger kiểm tra).
/// - `internet_connection_checker_plus` gửi HEAD request tới vài endpoint
///   để xác nhận có internet thật (chu kỳ `checkInterval`).
class ConnectivityNetworkStatusService implements NetworkStatusService {
  new({
    Connectivity? connectivity,
    Duration checkInterval = const Duration(seconds: 10),
  }) : _checker = InternetConnection.createInstance(
         checkInterval: checkInterval,
         triggerStream: (connectivity ?? Connectivity()).onConnectivityChanged,
       );

  final InternetConnection _checker;

  @override
  Stream<NetworkStatus> watch() => _checker.onStatusChange
      .map(
        (s) => s == InternetStatus.connected
            ? NetworkStatus.online
            : NetworkStatus.offline,
      )
      .distinct();

  @override
  Future<bool> isOnline() => _checker.hasInternetAccess;

  Future<void> dispose() => _checker.dispose();
}

@Riverpod(keepAlive: true)
NetworkStatusService networkStatusService(Ref ref) {
  final service = ConnectivityNetworkStatusService();
  ref.onDispose(service.dispose);
  return service;
}

/// Trạng thái mạng hiện tại. Mặc định coi là online cho tới khi có kết quả
/// kiểm tra đầu tiên (tránh banner offline nháy lên lúc mở app).
@Riverpod(keepAlive: true)
Stream<NetworkStatus> networkStatus(Ref ref) =>
    ref.watch(networkStatusServiceProvider).watch();

@riverpod
bool isOffline(Ref ref) =>
    ref.watch(networkStatusProvider).value == NetworkStatus.offline;
