# ADR-0001: Ghi lại quyết định kiến trúc bằng ADR

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Bối cảnh
Base project được dùng lại cho nhiều dự án. Người mới cần hiểu *vì sao* chọn như vậy, không chỉ *là gì*.

## Quyết định
Mỗi quyết định kiến trúc quan trọng được ghi thành một file `docs/adr/NNNN-<slug>.md`,
gồm 4 mục: Bối cảnh, Quyết định, Hệ quả, (tuỳ chọn) Phương án đã loại. ADR không sửa
sau khi Accepted. Muốn đổi thì viết ADR mới và đánh dấu ADR cũ là `Superseded by ADR-XXXX`.

## Hệ quả
Lịch sử kiến trúc nằm cùng code và được review qua PR.
