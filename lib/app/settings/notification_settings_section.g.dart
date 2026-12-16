// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_settings_section.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Trạng thái quyền thông báo, đọc lại mỗi lần mở Cài đặt.

@ProviderFor(notificationAuthorization)
final notificationAuthorizationProvider = NotificationAuthorizationProvider._();

/// Trạng thái quyền thông báo, đọc lại mỗi lần mở Cài đặt.

final class NotificationAuthorizationProvider
    extends
        $FunctionalProvider<
          AsyncValue<NotificationAuthorization>,
          NotificationAuthorization,
          FutureOr<NotificationAuthorization>
        >
    with
        $FutureModifier<NotificationAuthorization>,
        $FutureProvider<NotificationAuthorization> {
  /// Trạng thái quyền thông báo, đọc lại mỗi lần mở Cài đặt.
  NotificationAuthorizationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationAuthorizationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationAuthorizationHash();

  @$internal
  @override
  $FutureProviderElement<NotificationAuthorization> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<NotificationAuthorization> create(Ref ref) {
    return notificationAuthorization(ref);
  }
}

String _$notificationAuthorizationHash() =>
    r'40413895a5037d2fdb1d3b93952524427b747e3b';
