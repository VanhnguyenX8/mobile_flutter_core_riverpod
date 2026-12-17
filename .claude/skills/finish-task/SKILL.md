---
name: finish-task
description: Quy trình chốt một thay đổi trước khi commit — kiểm tra (verify), review kiến trúc bằng subagent, cập nhật docs/ADR, rồi đề xuất commit message. Dùng khi user nói "xong rồi", "chốt", "chuẩn bị commit", "review lại giúp".
<!-- tác dụng dùng để vô hiệu hóa gọi đối với text thường, chỉ được gọi khi tự gõ như /finshtask-->
disable-model-invocation: true
---

# Chốt thay đổi

1. **Phạm vi**: `git status --short` và `git diff --stat` để biết file đã đổi. Nhắc user nếu có
   file lạ (secret, build output, file sinh tự động ngoài dự kiến).
2. **Kiểm tra**: chạy skill `verify` (thêm `build` nếu đã đổi `android/`, `ios/`, `pubspec.yaml`).
   Dừng ở đây nếu còn lỗi.
3. **Review**: giao subagent `architecture-reviewer` review các file đã đổi. Sửa mục mức `chặn`;
   mục `nên sửa` thì sửa nếu nhỏ, còn lại liệt kê cho user quyết.
4. **Test còn thiếu**: logic mới chưa có test thì giao subagent `test-writer`.
5. **Tài liệu**: đổi hành vi/cấu hình thì cập nhật `docs/*.md`; quyết định kiến trúc mới thì
   thêm ADR (đánh số tiếp theo trong `docs/adr/`). Sửa `CLAUDE.md`/`.claude/rules/` nếu quy ước
   thay đổi.
6. **Commit message** (đề xuất, không tự commit trừ khi user yêu cầu): Conventional Commits tiếng
   Anh, ví dụ:
   ```
   feat(orders): add order list with offline cache

   - OrderRepository with networkFirst policy
   - orders table (schema v4) + migration test
   ```
7. Báo cáo: kết quả verify, phát hiện của review (đã sửa / còn lại), commit message đề xuất.
