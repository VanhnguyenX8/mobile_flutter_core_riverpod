---
name: add-endpoint
description: Thêm một API endpoint vào feature có sẵn (Retrofit method, DTO, mapper, repository method trả Result, chọn cache policy, test). Dùng khi user nói "gọi thêm API ...", "thêm endpoint", "lấy thêm dữ liệu từ server".
argument-hint: "<feature> <METHOD /path>"
---

# Thêm endpoint: $ARGUMENTS

1. **Xác nhận contract**: lấy JSON request/response thật (docs backend hoặc gọi thử nếu public).
   Ghi giả định vào doc comment của method nếu chưa chắc.
2. **DTO** trong `data/dtos/`: chỉ field app dùng; field có thể thiếu thì nullable hoặc có default.
3. **Retrofit** trong `data/datasources/<x>_api.dart`:
   - GET: thêm `@Extras() Map<String, dynamic> extras`.
   - Không cần token (login, public): `@Extra({skipAuthExtraKey: true})`.
4. **Cache policy** (`docs/network.md`):
   | Dữ liệu | Policy |
   | --- | --- |
   | Đã lưu vào Drift (offline-first) | `networkOnly` |
   | Ít đổi (danh mục, cấu hình) | `cacheFirst` |
   | Cần mới nhưng chấp nhận cũ khi offline | `networkFirst` |
   | POST/PUT/DELETE | không cần extras |
5. **Repository**: method mới trong interface (domain) và impl, `guard(() async { ... })`, map DTO →
   entity. Ghi xong thì cập nhật DB/invalidate key đồng bộ nếu feature offline-first.
6. **Lỗi đặc thù**: mã HTTP có ý nghĩa nghiệp vụ (409, 422...) → giữ `ServerFailure(statusCode)` và
   map thông điệp ở `shared/extensions/failure_message.dart` nếu cần chuỗi riêng.
7. **Test** repository với `FakeHttpAdapter`: thành công, lỗi 4xx/5xx, offline; kiểm tra
   `adapter.requests` (method, path, query, body).
8. Chạy `dart run build_runner build` rồi skill `verify`.
