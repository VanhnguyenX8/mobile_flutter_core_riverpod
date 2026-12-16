# Network

Mọi thành phần mạng nằm ở `lib/core/network/` và được cấp qua provider trong
`network_providers.dart`. Feature chỉ dùng `apiClientProvider` (hoặc `dioProvider` nếu cần
API cấp thấp). Lớp domain không import Dio (ADR-0002, ADR-0009).

## Thứ tự interceptor

```
Auth → Cache → Retry → Error → TalkerDioLogger (chỉ khi enableNetworkLogs)
```

| Interceptor | Việc làm |
|---|---|
| `AuthInterceptor` | Gắn `Authorization: Bearer`. Gặp 401 thì refresh token (một lần cho mọi request đang chờ), rồi gọi lại request. Bỏ qua bằng `extra: {skipAuthExtraKey: true}`. |
| `DioCacheInterceptor` | Đọc/ghi cache HTTP vào Drift (`DriftCacheStore`) theo policy của request. |
| `RetryInterceptor` (dio_smart_retry) | Thử lại 3 lần với backoff, **chỉ với method idempotent** (GET/HEAD/OPTIONS/PUT/DELETE), cho lỗi kết nối/timeout và 408/429/502/503/504. Tắt bằng `extra: {disableRetryExtraKey: true}`. |
| `ErrorInterceptor` | Đổi `DioException` thành `AppException` (đặt trong `err.error`). `guard()` sau đó map sang `Failure`. |
| `TalkerDioLogger` | Log request/response. Ẩn header `authorization` và `x-api-key`. |

Timeout mặc định: connect 15s, receive 30s, send 30s (`_createDio`).

### Format lỗi backend

`ErrorInterceptor` đọc body dạng `{ "code" | "error": "...", "message": "..." }`. Backend
dùng format khác thì sửa `_parseBody` trong `interceptors/error_interceptor.dart`.

## Refresh token

1. Request bị 401 → `AuthInterceptor` kiểm tra xem có lần refresh nào đang chạy không
   (`_refreshing`). Nếu có thì chờ kết quả của lần đó, nếu chưa thì khởi động lần mới.
   Vì vậy N request 401 cùng lúc chỉ tạo **1** lần gọi refresh.
2. Refresh thành công → lưu token mới vào `TokenStorage` (secure storage kèm cache trong bộ nhớ),
   rồi gọi lại request gốc (đánh dấu `auth.retried` để không lặp).
3. Refresh bị từ chối (400/401/403) → xoá token, gọi `SessionManager.expire()` (xoá DB, cache,
   prefs; giữ theme/locale), phát `SessionEvent.expired`, và trả `UnauthorizedFailure`.
4. Refresh lỗi mạng → **giữ phiên**, trả lỗi mạng cho request gốc.

Hợp đồng mặc định (`DioTokenRefresher`): `POST /auth/refresh { refreshToken }` trả về
`{ accessToken, refreshToken }`. Đổi `path`/tên field ở `tokenRefresherProvider`, hoặc tự
implement `TokenRefresher`. Request refresh dùng `refreshDioProvider`, một Dio **không** gắn
`AuthInterceptor`.

## Ba tầng cache

| Tầng | Công cụ | Dùng khi |
|---|---|---|
| Memory | `ref.cacheFor(duration)` (`cache/memory_cache.dart`) | Giữ state của provider autoDispose thêm một lúc sau khi rời màn hình. |
| HTTP | dio_cache_interceptor + `DriftCacheStore` (bảng `http_cache_entries`) | Response GET, chọn policy theo từng request. |
| Offline-first | `OfflineFirstSync` + bảng `sync_metadata` | Dữ liệu feature tự lưu vào bảng Drift riêng. Chỉ đồng bộ lại khi quá `maxAge`. |

### Policy cache HTTP (`AppCachePolicy`)

| Policy | Hành vi | Map sang |
|---|---|---|
| `networkOnly` | Luôn gọi mạng, không lưu. Mặc định của POST/PUT/PATCH/DELETE. | `noCache` |
| `cacheFirst` | Có cache (trong `maxStale`) thì trả luôn, không thì gọi mạng. | `forceCache` |
| `networkFirst` | Gọi mạng, lưu kết quả. Lỗi mạng/5xx thì trả cache. | `refreshForceCache` + `hitCacheOnNetworkFailure` |
| `staleWhileRevalidate` | Phát bản cache ngay, rồi phát bản mới từ mạng. | `ApiClient.getStaleWhileRevalidate` (Stream) |
| `standard` | Theo Cache-Control/ETag của server. | `request` |

```dart
final res = await api.get<Map<String, dynamic>>(
  '/products',
  policy: AppCachePolicy.networkFirst,
);

api.getStaleWhileRevalidate<Map<String, dynamic>>('/me').listen(...);
```

`maxStale` mặc định là 7 ngày (`HttpCacheConfig.defaultMaxStale`). Có thể truyền theo request.

### Invalidation

`HttpCacheManager` (`httpCacheManagerProvider`):

- `invalidate('/products/1', query: {...})` xoá theo key (key gồm method, URL, và query đã sắp xếp).
- `invalidatePrefix('/products')` xoá `/products`, `/products/…` và `/products?…`, nhưng không xoá `/products-old`.
- `clearAll()` xoá toàn bộ cache. `SessionManager` gọi nó khi logout hoặc hết phiên (qua `clearAllData`).

Gọi invalidate sau các mutation làm dữ liệu GET cũ đi.

### Version của cache

Key có tiền tố `v<HttpCacheConfig.schemaVersion>|`. Khi format response thay đổi không tương
thích, tăng `schemaVersion`. Lúc khởi động, `bootstrap` gọi `purgeOutdatedVersions()` để xoá
entry của version cũ.

## Trạng thái mạng và banner offline

`networkStatusProvider` kết hợp connectivity_plus (đổi giao diện mạng) với
internet_connection_checker_plus (kiểm tra có Internet thật). `isOfflineProvider` được
`OfflineBanner` dùng, và banner này đã bọc sẵn toàn app trong `App.builder`.

## Certificate pinning

Pinning bật/tắt theo flavor qua `FlavorConfig.enableCertificatePinning` và
`certificatePins` (base64 SHA-256 của **toàn bộ certificate DER**, gồm leaf hoặc intermediate).

Lấy pin:

```bash
openssl s_client -connect api.example.com:443 -servername api.example.com </dev/null \
  | openssl x509 -outform DER | openssl dgst -sha256 -binary | base64
```

Luôn khai báo **ít nhất 2 pin** (pin hiện tại và pin dự phòng của certificate kế tiếp), để
đổi certificate không làm hỏng app đang chạy ngoài thực tế. Sau đó, trong `main_staging.dart` /
`main_prod.dart`:

```dart
enableCertificatePinning: true,
certificatePins: {'<pin-hiện-tại>', '<pin-dự-phòng>'},
```

Pinning chỉ chạy trên mobile/desktop (`IOHttpClientAdapter`). Web dùng cơ chế của trình duyệt.

## Pagination

Xem ADR-0010. Notifier dùng `mixin PaginatedNotifier<T, K>` và cài `fetchPage`. UI dùng
`PaginatedListView`, đã có sẵn pull-to-refresh, infinite scroll và footer retry.
