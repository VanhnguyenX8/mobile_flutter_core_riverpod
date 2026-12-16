import 'package:mobile_flutter_core/app/bootstrap.dart';
import 'package:mobile_flutter_core/core/config/env/app_env.dart';
import 'package:mobile_flutter_core/core/config/env/env_dev.dart';
import 'package:mobile_flutter_core/core/config/flavor.dart';
import 'package:mobile_flutter_core/core/config/flavor_config.dart';
import 'package:mobile_flutter_core/core/firebase/options/firebase_options_dev.dart'
    as firebase;

Future<void> main() => bootstrap(
  FlavorConfig(
    flavor: Flavor.dev,
    appName: 'Core Dev',
    env: AppEnv(apiBaseUrl: EnvDev.apiBaseUrl, apiKey: EnvDev.apiKey),
    enableNetworkLogs: true,
    enableCertificatePinning: false,
  ),
  firebaseOptions: () => firebase.DefaultFirebaseOptions.currentPlatform,
);
