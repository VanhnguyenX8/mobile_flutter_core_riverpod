/// Giá trị cấu hình đọc từ file `.env.<flavor>` (qua envied).
///
/// Mỗi `main_<flavor>.dart` chỉ import class envied của flavor đó, nên khi
/// build, tree-shaking sẽ loại bỏ secrets của các flavor khác khỏi binary.
final class AppEnv {
  const new({required this.apiBaseUrl, required this.apiKey});

  final String apiBaseUrl;
  final String apiKey;
}
