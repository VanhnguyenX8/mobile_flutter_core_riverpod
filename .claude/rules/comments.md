---
paths:
  - "lib/**/*.dart"
  - "test/**/*.dart"
  - "tool/**/*.dart"
---

# Comment

- Ngôn ngữ: comment và doc comment viết **tiếng Việt có dấu**. Tên định danh, log
  (`talker.info(...)`), message của exception kỹ thuật và tên test viết tiếng Anh (tên test tiếng
  Việt cũng được nếu mô tả hành vi người dùng).
- Comment giải thích **vì sao** (ràng buộc, trade-off, bug của thư viện), không lặp lại code làm
  gì. Không comment hiển nhiên kiểu `// gọi API`.
- API public (class, method, provider) có `///` doc comment một câu đầu ngắn gọn. Tham chiếu
  symbol trong scope bằng `[Ten]`; symbol ngoài scope hoặc tham số freezed thì dùng backtick
  `` `ten` `` (lint `comment_references`).
- `// ignore: <lint>` luôn có một dòng comment lý do ngay phía trên (lint `document_ignores`).
- Không để `TODO`/`FIXME` rỗng. Nếu thật sự cần: `// TODO(ten-nguoi): việc cụ thể, link issue`.
- Không để code bị comment-out; xoá đi (git giữ lịch sử).
- Khi đổi hành vi, cập nhật comment và doc liên quan (`docs/*.md`, ADR) trong cùng thay đổi.
