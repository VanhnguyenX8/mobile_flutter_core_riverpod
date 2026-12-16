import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/app/startup/app_update.dart';
import 'package:mobile_flutter_core/core/firebase/remote_config_service.dart';

void main() {
  group('isVersionOlder', () {
    test('compares major.minor.patch numerically', () {
      expect(isVersionOlder('1.2.3', '1.2.4'), isTrue);
      expect(isVersionOlder('1.9.0', '1.10.0'), isTrue);
      expect(isVersionOlder('2.0.0', '1.99.99'), isFalse);
      expect(isVersionOlder('1.2.3', '1.2.3'), isFalse);
    });

    test('ignores pre-release and build suffixes', () {
      expect(isVersionOlder('1.2.3+45', '1.2.3'), isFalse);
      expect(isVersionOlder('1.2.3-dev', '1.2.4'), isTrue);
    });

    test('missing parts count as 0', () {
      expect(isVersionOlder('1.2', '1.2.0'), isFalse);
      expect(isVersionOlder('1', '1.0.1'), isTrue);
    });

    test('a malformed minimum never blocks users', () {
      expect(isVersionOlder('1.0.0', 'abc'), isFalse);
      expect(isVersionOlder('1.0.0', ''), isFalse);
    });
  });

  group('AppUpdateStatus.fromRemoteConfig', () {
    test('defaults do not require an update', () {
      final status = AppUpdateStatus.fromRemoteConfig(
        const DefaultsRemoteConfigService(),
        currentVersion: '1.0.0',
      );

      expect(status.isRequired, isFalse);
      expect(status.updateUrl, isNull);
    });

    test('requires an update below min_app_version', () {
      final status = AppUpdateStatus.fromRemoteConfig(
        const DefaultsRemoteConfigService({
          RemoteConfigKeys.minAppVersion: '2.0.0',
          RemoteConfigKeys.updateUrl: ' https://store.test/app ',
        }),
        currentVersion: '1.4.0',
      );

      expect(status.isRequired, isTrue);
      expect(status.minimumVersion, '2.0.0');
      expect(status.updateUrl, 'https://store.test/app');
    });
  });
}
