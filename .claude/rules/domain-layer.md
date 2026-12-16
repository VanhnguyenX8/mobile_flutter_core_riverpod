---
paths:
  - "lib/features/*/domain/**"
---

# Domain layer

- Chỉ Dart thuần. Import được phép: `dart:*`, `package:meta`, `package:freezed_annotation`,
  `core/error/` (`Result`, `Failure`), `core/pagination/pagination.dart`, domain của chính
  feature.
- **Cấm**: `package:flutter/*`, `material_ui`, `dio`, `retrofit`, `firebase_*`, `drift`,
  `riverpod*`, `data/`, `presentation/`.
- Entity: freezed, bất biến, không có `fromJson` (JSON thuộc DTO ở `data/dtos`).
- Repository là `abstract interface class`, mọi method trả `Future<Result<T>>` hoặc `Stream<T>`;
  không ném exception ra ngoài.
- Không tạo class use case chỉ để gọi thẳng một method repository (ADR-0011). Thêm use case khi
  logic phối hợp nhiều repository hoặc có quy tắc nghiệp vụ.
