# ADR-0009: Tầng network bằng Dio, cache HTTP lưu trong Drift

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Bối cảnh
App cần: refresh token an toàn khi nhiều request cùng lúc bị 401, retry không tạo trùng dữ
liệu, cache chọn được theo từng endpoint, chạy được khi offline, và xoá sạch dữ liệu khi
logout. Domain phải độc lập với Dio.

## Quyết định
- **Dio 5** với interceptor theo thứ tự cố định: Auth → Cache → Retry → Error → Logger
  (chỉ khi bật `enableNetworkLogs`). Auth đứng đầu để request gọi lại sau refresh đi qua toàn
  bộ chuỗi. Error đứng cuối, nên chỉ thấy lỗi cuối cùng sau khi đã retry và fallback cache.
- **Refresh token kiểu single-flight**: một `Future` chung (`_refreshing`) đóng vai trò lock.
  Refresh dùng một Dio riêng không có AuthInterceptor. Phân biệt rõ: bị từ chối thì hết phiên
  (`SessionManager.expire`), còn lỗi mạng thì giữ phiên.
- **Retry** bằng dio_smart_retry, chỉ cho method idempotent và lỗi tạm thời.
- **Lỗi**: `ErrorInterceptor` đổi `DioException` → `AppException`. `guard()` map tiếp sang
  `Failure` (ADR-0006). Repository trả `Result<T>` nên Dio không lọt vào domain.
- **Cache HTTP**: dio_cache_interceptor với `CacheStore` tự viết trên Drift (`DriftCacheStore`),
  không dùng Hive hay file store. Lý do: một DB duy nhất, xoá được trong cùng transaction lúc
  logout, query được theo prefix, và có migration.
  - Policy của app (`AppCachePolicy`) bọc policy của thư viện. networkFirst dùng
    `refreshForceCache`, vì nhiều API không gửi Cache-Control mà vẫn cần lưu để làm fallback.
  - Stale-while-revalidate cài trong `ApiClient` dưới dạng `Stream` (bản cache rồi đến bản
    mới), vì một request HTTP chỉ trả về một response.
  - Key là `v<schemaVersion>|METHOD url` với query đã sắp xếp. Tăng version thì entry cũ bị
    purge lúc khởi động.
- **Memory cache** dùng `ref.cacheFor` (keepAlive có hẹn giờ). **Offline-first** dùng
  `OfflineFirstSync` cùng bảng `sync_metadata` (dedupe request trùng, kiểm tra `maxAge`).
- **Certificate pinning** bật/tắt theo flavor, so khớp SHA-256 của certificate DER trong
  `IOHttpClientAdapter.validateCertificate`.
- **Trạng thái mạng**: kết hợp connectivity_plus với internet_connection_checker_plus (kiểm tra
  Internet thật), hiển thị bằng `OfflineBanner` toàn app.

## Hệ quả
- Feature chỉ cần `ApiClient` và chọn policy cho mỗi GET. Mutation luôn là `networkOnly`
  và phải gọi `HttpCacheManager.invalidate*` cho dữ liệu liên quan.
- Đổi hợp đồng refresh hoặc format lỗi của backend chỉ cần sửa `DioTokenRefresher` /
  `ErrorInterceptor._parseBody`.
- Cache nằm trong SQLite, nên response rất lớn (file, ảnh) **không** nên đi qua cache này.
