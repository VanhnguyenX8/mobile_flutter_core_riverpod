// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Danh sách products có phân trang (offset).

@ProviderFor(ProductList)
final productListProvider = ProductListProvider._();

/// Danh sách products có phân trang (offset).
final class ProductListProvider
    extends $AsyncNotifierProvider<ProductList, PaginationState<Product, int>> {
  /// Danh sách products có phân trang (offset).
  ProductListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'productListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$productListHash();

  @$internal
  @override
  ProductList create() => ProductList();
}

String _$productListHash() => r'241d3302b2627bd93af62e6bcf96ee20c2fe2b32';

/// Danh sách products có phân trang (offset).

abstract class _$ProductList
    extends $AsyncNotifier<PaginationState<Product, int>> {
  FutureOr<PaginationState<Product, int>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<PaginationState<Product, int>>,
              PaginationState<Product, int>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<PaginationState<Product, int>>,
                PaginationState<Product, int>
              >,
              AsyncValue<PaginationState<Product, int>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Chi tiết product, đọc từ DB (cập nhật ngay khi DB đổi) và đồng bộ từ
/// server khi dữ liệu đã cũ.
///
/// - DB có dữ liệu: hiện ngay, kể cả khi offline.
/// - DB chưa có: chờ sync. Sync lỗi thì phát lỗi.

@ProviderFor(productDetail)
final productDetailProvider = ProductDetailFamily._();

/// Chi tiết product, đọc từ DB (cập nhật ngay khi DB đổi) và đồng bộ từ
/// server khi dữ liệu đã cũ.
///
/// - DB có dữ liệu: hiện ngay, kể cả khi offline.
/// - DB chưa có: chờ sync. Sync lỗi thì phát lỗi.

final class ProductDetailProvider
    extends $FunctionalProvider<AsyncValue<Product>, Product, Stream<Product>>
    with $FutureModifier<Product>, $StreamProvider<Product> {
  /// Chi tiết product, đọc từ DB (cập nhật ngay khi DB đổi) và đồng bộ từ
  /// server khi dữ liệu đã cũ.
  ///
  /// - DB có dữ liệu: hiện ngay, kể cả khi offline.
  /// - DB chưa có: chờ sync. Sync lỗi thì phát lỗi.
  ProductDetailProvider._({
    required ProductDetailFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'productDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$productDetailHash();

  @override
  String toString() {
    return r'productDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Product> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Product> create(Ref ref) {
    final argument = this.argument as int;
    return productDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProductDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$productDetailHash() => r'31480cf3dd3aa9513126c8919ae8bd6574a65c2b';

/// Chi tiết product, đọc từ DB (cập nhật ngay khi DB đổi) và đồng bộ từ
/// server khi dữ liệu đã cũ.
///
/// - DB có dữ liệu: hiện ngay, kể cả khi offline.
/// - DB chưa có: chờ sync. Sync lỗi thì phát lỗi.

final class ProductDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Product>, int> {
  ProductDetailFamily._()
    : super(
        retry: null,
        name: r'productDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Chi tiết product, đọc từ DB (cập nhật ngay khi DB đổi) và đồng bộ từ
  /// server khi dữ liệu đã cũ.
  ///
  /// - DB có dữ liệu: hiện ngay, kể cả khi offline.
  /// - DB chưa có: chờ sync. Sync lỗi thì phát lỗi.

  ProductDetailProvider call(int id) =>
      ProductDetailProvider._(argument: id, from: this);

  @override
  String toString() => r'productDetailProvider';
}

/// Danh mục (ít đổi): HTTP cache `cacheFirst` + giữ trong bộ nhớ 10 phút.

@ProviderFor(productCategories)
final productCategoriesProvider = ProductCategoriesProvider._();

/// Danh mục (ít đổi): HTTP cache `cacheFirst` + giữ trong bộ nhớ 10 phút.

final class ProductCategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// Danh mục (ít đổi): HTTP cache `cacheFirst` + giữ trong bộ nhớ 10 phút.
  ProductCategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'productCategoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$productCategoriesHash();

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    return productCategories(ref);
  }
}

String _$productCategoriesHash() => r'303f69f77c5106329b15776f079ce7fbe8820c6b';

/// Tạo / sửa / xoá product. `state` dùng để hiện loading trên nút.

@ProviderFor(ProductMutation)
final productMutationProvider = ProductMutationProvider._();

/// Tạo / sửa / xoá product. `state` dùng để hiện loading trên nút.
final class ProductMutationProvider
    extends $AsyncNotifierProvider<ProductMutation, void> {
  /// Tạo / sửa / xoá product. `state` dùng để hiện loading trên nút.
  ProductMutationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'productMutationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$productMutationHash();

  @$internal
  @override
  ProductMutation create() => ProductMutation();
}

String _$productMutationHash() => r'e3bef29942a4b65ec2b68cb6e1bbbaace2624dc2';

/// Tạo / sửa / xoá product. `state` dùng để hiện loading trên nút.

abstract class _$ProductMutation extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
