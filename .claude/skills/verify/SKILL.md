---
name: verify
description: Chạy chuỗi kiểm tra của repo (codegen, l10n, format, analyze --fatal-infos, test, tuỳ chọn build APK) và sửa lỗi cho tới khi sạch. Dùng sau mỗi thay đổi code, trước khi báo xong việc, hoặc khi user nói "kiểm tra", "verify", "chạy test".
argument-hint: "[build]"
---

# Verify

Chạy lần lượt, dừng ở bước lỗi, sửa nguyên nhân gốc rồi chạy lại từ bước đó.

1. **Codegen** (khi đã sửa file có `part '*.g.dart'`/`*.freezed.dart`, routes, DB, DTO):
   `dart run build_runner build`
   - Đã sửa `.env.*`: `dart run build_runner clean` trước (envied không theo dõi `.env`).
   - Lỗi `analyzer` không tương thích: kiểm tra pin `analyzer` trong `pubspec.yaml` (dev deps).
2. **l10n** (khi đã sửa `lib/l10n/arb/*.arb`): `flutter gen-l10n`.
3. **Format**: `dart format lib test tool`.
4. **Analyze**: `flutter analyze --fatal-infos` → phải là `No issues found!`.
   - Sửa đúng lint, không thêm `// ignore:` trừ khi có lý do thật (kèm comment giải thích).
   - Không sửa `analysis_options.yaml` để né lỗi.
5. **Test**: `flutter test` → `All tests passed!`.
   - Test fail do thay đổi hành vi có chủ đích: cập nhật test và nói rõ với user.
6. **Build** (khi `$ARGUMENTS` có `build`, hoặc đã sửa `android/`, `ios/`, plugin native, pubspec):
   `flutter build apk --debug --flavor dev -t lib/main_dev.dart` (lần đầu có thể > 10 phút: chạy
   nền).

## Báo cáo
Một dòng cho mỗi bước: ✅ / ❌ kèm số liệu (`121 tests passed`, `No issues found`). Bước bỏ qua thì
ghi lý do. Không nói "đã xong" khi còn bước ❌.
