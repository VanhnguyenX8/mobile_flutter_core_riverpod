// Placeholder: Firebase CHƯA được cấu hình cho flavor prod.
//
// Ghi đè file này bằng (xem docs/firebase.md):
//   flutterfire configure --project=<firebase-project-prod> \
//     --out=lib/core/firebase/options/firebase_options_prod.dart \
//     --android-package-name=com.example.mobile_flutter_core \
//     --ios-bundle-id=com.example.mobile_flutter_core \
//     --android-out=android/app/src/prod/google-services.json \
//     --ios-out=ios/config/prod/GoogleService-Info.plist
//
// Khi chưa cấu hình, bootstrap bắt UnsupportedError bên dưới và chạy app
// không có Firebase (Crashlytics/Analytics/Remote Config/Push dùng bản no-op).
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
    'Firebase chưa được cấu hình cho flavor prod. Chạy flutterfire configure '
    '(docs/firebase.md).',
  );
}
