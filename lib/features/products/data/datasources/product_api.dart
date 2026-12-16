import 'package:dio/dio.dart';
import 'package:mobile_flutter_core/features/products/data/dtos/product_dto.dart';
import 'package:retrofit/retrofit.dart';

part 'product_api.g.dart';

/// Endpoint products (Retrofit). Lỗi HTTP đi qua chuỗi interceptor của Dio
/// (Auth → Cache → Retry → Error), nên ném `DioException` chứa
/// `AppException`. Repository bọc bằng `guard()` để đổi thành `Failure`.
///
/// Tham số `extras` dùng để chọn cache policy cho từng request
/// (`cacheOptionsFor(...).toExtra()`).
@RestApi()
abstract class ProductApi {
  factory(Dio dio) = _ProductApi;

  /// Chỉ lấy các field app dùng, để response nhỏ hơn.
  static const listFields =
      'id,title,description,category,price,stock,rating,thumbnail';

  @GET('/products')
  Future<ProductPageDto> getProducts(
    @Query('limit') int limit,
    @Query('skip') int skip,
    @Query('select') String select,
    @Extras() Map<String, dynamic> extras,
  );

  @GET('/products/{id}')
  Future<ProductDto> getProduct(
    @Path('id') int id,
    @Extras() Map<String, dynamic> extras,
  );

  @POST('/products/add')
  Future<ProductDto> create(@Body() ProductRequestDto body);

  @PUT('/products/{id}')
  Future<ProductDto> update(@Path('id') int id, @Body() ProductRequestDto body);

  @DELETE('/products/{id}')
  Future<void> delete(@Path('id') int id);
}
