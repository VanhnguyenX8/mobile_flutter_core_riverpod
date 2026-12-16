import 'package:mobile_flutter_core/app/bootstrap.dart';
import 'package:mobile_flutter_core/core/config/env/app_env.dart';
import 'package:mobile_flutter_core/core/config/env/env_staging.dart';
import 'package:mobile_flutter_core/core/config/flavor.dart';
import 'package:mobile_flutter_core/core/config/flavor_config.dart';
import 'package:mobile_flutter_core/core/firebase/options/firebase_options_staging.dart'
    as firebase;

Future<void> main() => bootstrap(
  FlavorConfig(
    flavor: Flavor.staging,
    appName: 'Core Staging',
    env: AppEnv(apiBaseUrl: EnvStaging.apiBaseUrl, apiKey: EnvStaging.apiKey),
    enableNetworkLogs: false,
    // Bật khi đã có pin thật của server (xem docs/network.md).
    enableCertificatePinning: false,
  ),
  firebaseOptions: () => firebase.DefaultFirebaseOptions.currentPlatform,
);
