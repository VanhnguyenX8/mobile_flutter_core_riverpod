import 'package:envied/envied.dart';

part 'env_staging.g.dart';

@Envied(path: '.env.staging', obfuscate: true, requireEnvFile: true)
abstract final class EnvStaging {
  @EnviedField(varName: 'API_BASE_URL')
  static final String apiBaseUrl = _EnvStaging.apiBaseUrl;

  @EnviedField(varName: 'API_KEY')
  static final String apiKey = _EnvStaging.apiKey;
}
