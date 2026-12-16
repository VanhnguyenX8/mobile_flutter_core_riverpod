---
name: add-translation
description: Thêm hoặc sửa chuỗi hiển thị (l10n) cho cả tiếng Anh và tiếng Việt, có placeholder đúng kiểu, rồi sinh lại AppLocalizations. Dùng khi thêm text UI mới, sửa câu chữ, hoặc thấy chuỗi hard-code trong widget.
argument-hint: "<key> <nội dung>"
---

# Thêm chuỗi l10n: $ARGUMENTS

1. Kiểm tra key tương tự đã có chưa (`Grep` trong `lib/l10n/arb/app_en.arb`); dùng lại nếu nghĩa
   giống (`commonSave`, `commonCancel`, `errorGeneric`...).
2. Thêm vào **cuối** `lib/l10n/arb/app_en.arb` (giữ JSON hợp lệ, dấu phẩy):
   ```json
   "ordersCount": "{count} orders",
   "@ordersCount": {
     "placeholders": { "count": { "type": "int" } }
   }
   ```
   Số nhiều: `"{count, plural, =0{No orders} =1{1 order} other{{count} orders}}"`.
3. Thêm cùng key vào `lib/l10n/arb/app_vi.arb` (không cần khối `@key`), tiếng Việt có dấu.
4. `flutter gen-l10n`.
5. Dùng trong widget: `context.l10n.ordersCount(n)`; thay mọi chuỗi hard-code liên quan.
6. Test widget so khớp chuỗi tiếng Anh (locale mặc định của test) thì cập nhật theo.
7. `flutter analyze --fatal-infos`.
