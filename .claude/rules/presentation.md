---
paths:
  - "lib/features/*/presentation/**"
  - "lib/app/**"
  - "lib/shared/**"
---

# Presentation, app, shared

- Material: `import 'package:material_ui/material_ui.dart';`.
- State: notifier sinh bằng `@riverpod`; widget là `ConsumerWidget`/`ConsumerStatefulWidget`.
  Danh sách phân trang dùng `PaginatedNotifier` + `PaginatedListView`.
- Hiển thị `AsyncValue`: loading → `LoadingView`/spinner, lỗi → `ErrorView` với
  `failure.localizedMessage(context.l10n)` (`shared/extensions/failure_message.dart`), rỗng → `EmptyView`.
- Chuỗi: `context.l10n.xxx`. Token: `context.spacing`, `context.radii`, `context.typography`,
  `context.colorScheme`, `context.appColors`.
- Page trong `features/` **không import** `app/router/routes.dart`; nhận callback. Thêm route mới
  ở `app/router/routes.dart` (typed `GoRouteData`), rồi chạy build_runner.
- Màn hình phải chạy được ở cả màn nhỏ (dùng `Wrap`/`Flexible` thay vì `Row` cứng) và màn rộng
  (`MaxWidthBox` từ `shared/layout/responsive.dart`).
- Hành động phá huỷ (xoá, đăng xuất) hỏi lại bằng `AppDialog.confirm(destructive: true)`.
