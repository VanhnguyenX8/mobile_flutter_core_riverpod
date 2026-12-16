// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_topics.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Lựa chọn topic của user (lưu trong [KeyValueStore], bị xoá khi logout
/// cùng dữ liệu user) và đồng bộ subscribe với FCM.

@ProviderFor(NotificationTopics)
final notificationTopicsProvider = NotificationTopicsProvider._();

/// Lựa chọn topic của user (lưu trong [KeyValueStore], bị xoá khi logout
/// cùng dữ liệu user) và đồng bộ subscribe với FCM.
final class NotificationTopicsProvider
    extends $AsyncNotifierProvider<NotificationTopics, Set<NotificationTopic>> {
  /// Lựa chọn topic của user (lưu trong [KeyValueStore], bị xoá khi logout
  /// cùng dữ liệu user) và đồng bộ subscribe với FCM.
  NotificationTopicsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationTopicsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationTopicsHash();

  @$internal
  @override
  NotificationTopics create() => NotificationTopics();
}

String _$notificationTopicsHash() =>
    r'2078f90bc8baabbaf6308e7b73406c6a7ad8b23e';

/// Lựa chọn topic của user (lưu trong [KeyValueStore], bị xoá khi logout
/// cùng dữ liệu user) và đồng bộ subscribe với FCM.

abstract class _$NotificationTopics
    extends $AsyncNotifier<Set<NotificationTopic>> {
  FutureOr<Set<NotificationTopic>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<Set<NotificationTopic>>, Set<NotificationTopic>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<Set<NotificationTopic>>,
                Set<NotificationTopic>
              >,
              AsyncValue<Set<NotificationTopic>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
