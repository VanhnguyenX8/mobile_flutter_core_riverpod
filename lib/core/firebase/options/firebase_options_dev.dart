// Placeholder: Firebase CHƯA được cấu hình cho flavor dev.
//
// Ghi đè file này bằng (xem docs/firebase.md):
//   flutterfire configure --project=<firebase-project-dev> \
//     --out=lib/core/firebase/options/firebase_options_dev.dart \
//     --android-package-name=com.example.mobile_flutter_core.dev \
//     --ios-bundle-id=com.example.mobile_flutter_core.dev \
//     --android-out=android/app/src/dev/google-services.json \
//     --ios-out=ios/config/dev/GoogleService-Info.plist
//
// Khi chưa cấu hình, bootstrap bắt UnsupportedError bên dưới và chạy app
// không có Firebase (Crashlytics/Analytics/Remote Config/Push dùng bản no-op).
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
    'Firebase chưa được cấu hình cho flavor dev. Chạy flutterfire configure '
    '(docs/firebase.md).',
  );
}
