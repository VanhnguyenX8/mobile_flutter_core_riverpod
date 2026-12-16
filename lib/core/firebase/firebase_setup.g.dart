// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'firebase_setup.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `true` khi Firebase đã khởi tạo thành công. Override trong `bootstrap`.

@ProviderFor(firebaseEnabled)
final firebaseEnabledProvider = FirebaseEnabledProvider._();

/// `true` khi Firebase đã khởi tạo thành công. Override trong `bootstrap`.

final class FirebaseEnabledProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// `true` khi Firebase đã khởi tạo thành công. Override trong `bootstrap`.
  FirebaseEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firebaseEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firebaseEnabledHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return firebaseEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$firebaseEnabledHash() => r'5deb8716b9abf81f97a04b8b3c816c70b4ec69fe';

/// Firestore (offline persistence đã bật trong [setUpFirebase]). Feature truy
/// cập qua repository, không gọi trực tiếp từ UI.
///
/// Ném [StateError] khi Firebase chưa bật, để repository dùng Firestore báo
/// lỗi rõ ràng thay vì treo.

@ProviderFor(firestore)
final firestoreProvider = FirestoreProvider._();

/// Firestore (offline persistence đã bật trong [setUpFirebase]). Feature truy
/// cập qua repository, không gọi trực tiếp từ UI.
///
/// Ném [StateError] khi Firebase chưa bật, để repository dùng Firestore báo
/// lỗi rõ ràng thay vì treo.

final class FirestoreProvider
    extends
        $FunctionalProvider<
          FirebaseFirestore,
          FirebaseFirestore,
          FirebaseFirestore
        >
    with $Provider<FirebaseFirestore> {
  /// Firestore (offline persistence đã bật trong [setUpFirebase]). Feature truy
  /// cập qua repository, không gọi trực tiếp từ UI.
  ///
  /// Ném [StateError] khi Firebase chưa bật, để repository dùng Firestore báo
  /// lỗi rõ ràng thay vì treo.
  FirestoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firestoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firestoreHash();

  @$internal
  @override
  $ProviderElement<FirebaseFirestore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FirebaseFirestore create(Ref ref) {
    return firestore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FirebaseFirestore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FirebaseFirestore>(value),
    );
  }
}

String _$firestoreHash() => r'6a97aa2ee60f90b60ca76b17938e270f05ca0052';
