# ADR-0011: Feature mẫu auth và products

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Bối cảnh
Base project cần hai feature mẫu để team copy khi làm feature mới: một cho đăng nhập (đi qua
refresh token và redirect của router) và một cho CRUD có phân trang, chạy được offline.

## Quyết định
### Backend mẫu
- Dùng `https://dummyjson.com` (`API_BASE_URL` trong `.env.<flavor>`). Endpoint của nó khớp
  hợp đồng mặc định của Phase 3: `POST /auth/login`, `POST /auth/refresh`, `GET /auth/me`,
  `GET/POST/PUT/DELETE /products`.
- Giới hạn của dummyjson: ghi dữ liệu chỉ là **giả lập**. `POST /products/add` luôn trả id 195,
  sửa hoặc xoá product mới tạo trả 404, và tài khoản tạo qua `POST /users/add` không đăng
  nhập được. Tài khoản demo là `emilys` / `emilyspass`.

### Cấu trúc
- `domain/`: entity (freezed) và interface repository. Không có class use case riêng khi nó
  chỉ gọi thẳng repository. Chỉ thêm use case khi logic dùng nhiều repository.
- `data/`: DTO (json_serializable), API (Retrofit), mapper, repository implementation kèm
  provider. Lỗi được `guard()` đổi thành `Result`.
- `presentation/`: notifier (Riverpod) và page. **Page không import routes**: router truyền
  callback điều hướng (`onOpen`, `onSaved`...), nên feature không phụ thuộc lẫn nhau hay vào
  lớp `app/`.
- Màn Settings ở `lib/app/settings/` vì nó ghép cài đặt app với phiên đăng nhập.

### Auth
- `AuthSession` (keepAlive) là nguồn sự thật cho UI: `AuthUnknown` → `Authenticated` /
  `Unauthenticated(reason)`. Nó nghe `AuthRepository.sessionEnded`, nên refresh token bị từ
  chối ở bất kỳ request nào cũng đưa user về Login.
- Router không rebuild khi auth đổi. `AuthSession` được đẩy vào `refreshListenable` để chạy
  lại `redirect`. Hàm `authRedirect` là hàm thuần, có unit test, và giữ deep link qua query
  `from` (chỉ nhận path nội bộ, chống open redirect). Chủ động đăng xuất thì không giữ trang cũ.
- Thông tin user được lưu trong preferences để mở app offline. Token chỉ nằm trong secure storage.
- Khi app resume (cách nhau ít nhất 1 phút): gọi `/auth/me`. Access token hết hạn thì
  AuthInterceptor tự refresh.

### Products (offline-first)
- Bảng `products` là nguồn dữ liệu duy nhất. Cột `listPosition` giữ thứ tự của server, nên
  đọc một trang từ DB vẫn đúng thứ tự khi offline.
- Mỗi trang là một tài nguyên của `OfflineFirstSync` (`products/list?offset=&limit=`,
  `maxAge` 5 phút). Phần `cursor` lưu `total`, để biết còn trang sau khi offline.
  Pull-to-refresh xoá metadata của mọi trang, rồi tải lại trang đầu.
- Ghi trang mới: gỡ `listPosition` của các phần tử đang chiếm khoảng đó, rồi upsert. Phần tử
  bị xoá trên server sẽ không còn hiện, nhưng row vẫn giữ để màn chi tiết đang mở không bị lỗi.
- Products không dùng HTTP cache (`networkOnly`) vì DB đã là cache. Danh mục (ít đổi) dùng
  `cacheFirst` và `ref.cacheFor`.
- Mutation (tạo, sửa, xoá) gọi server trước, ghi DB sau khi thành công, rồi cập nhật danh
  sách đang hiển thị (`upsertLocal` / `removeLocal`). Không ghi khi offline: app báo lỗi mạng.
  Hàng đợi ghi offline (outbox) là phần mở rộng có chủ đích, chưa có trong base.

### Riverpod
- Tắt auto-retry của Riverpod 3 trong `bootstrap` (`retry: (_, _) => null`). Tầng network đã
  retry đúng loại lỗi. Retry thêm ở provider sẽ gọi API lặp lại cả khi lỗi 4xx.

## Hệ quả
- Feature mới copy theo `products`. Script sinh feature (Phase 7) sẽ dựa trên cấu trúc này.
- Thêm bảng cho feature thì phải sửa `core/database`. Đây là đánh đổi để giữ hướng phụ thuộc
  `features → core`.
