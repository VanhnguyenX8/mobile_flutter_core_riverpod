import 'package:material_ui/material_ui.dart';

/// Màn hiện trong lúc khôi phục phiên đăng nhập. Không tự điều hướng:
/// router redirect sang Home/Login khi `AuthSession` có kết quả.
///
/// Phase 4 bổ sung kiểm tra force update (Remote Config) trước bước này.
class SplashPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
