import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/app/settings/app_settings.dart';
import 'package:mobile_flutter_core/core/storage/key_value_store.dart';
import 'package:mocktail/mocktail.dart';

class _MockKeyValueStore extends Mock implements KeyValueStore;

void main() {
  late _MockKeyValueStore store;

  setUp(() {
    store = _MockKeyValueStore();
    when(() => store.setString(any(), any())).thenAnswer((_) async {});
    when(() => store.remove(any())).thenAnswer((_) async {});
  });

  ProviderContainer makeContainer({AppSettings initial = const AppSettings()}) {
    final container = ProviderContainer(
      overrides: [
        keyValueStoreProvider.overrideWithValue(store),
        initialAppSettingsProvider.overrideWithValue(initial),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('AppSettingsStorage.load', () {
    test('returns defaults when nothing is stored', () async {
      when(() => store.getString(any())).thenAnswer((_) async => null);

      final settings = await AppSettingsStorage(store).load();

      expect(settings, const AppSettings());
    });

    test('parses stored theme and supported locale', () async {
      when(() => store.getString(PreferenceKeys.themeMode))
          .thenAnswer((_) async => 'dark');
      when(() => store.getString(PreferenceKeys.locale))
          .thenAnswer((_) async => 'vi');

      final settings = await AppSettingsStorage(store).load();

      expect(settings.themeMode, ThemeMode.dark);
      expect(settings.locale, const Locale('vi'));
    });

    test('ignores unknown values', () async {
      when(() => store.getString(PreferenceKeys.themeMode))
          .thenAnswer((_) async => 'neon');
      when(() => store.getString(PreferenceKeys.locale))
          .thenAnswer((_) async => 'fr');

      expect(await AppSettingsStorage(store).load(), const AppSettings());
    });
  });

  group('AppSettingsController', () {
    test('starts from the preloaded settings', () {
      const initial = AppSettings(themeMode: ThemeMode.dark);
      final container = makeContainer(initial: initial);

      expect(container.read(appSettingsControllerProvider), initial);
    });

    test('setThemeMode updates state and persists', () async {
      final container = makeContainer();

      await container
          .read(appSettingsControllerProvider.notifier)
          .setThemeMode(ThemeMode.light);

      expect(
        container.read(appSettingsControllerProvider).themeMode,
        ThemeMode.light,
      );
      verify(() => store.setString(PreferenceKeys.themeMode, 'light'))
          .called(1);
    });

    test('setLocale(null) resets to system and removes the key', () async {
      final container = makeContainer(
        initial: const AppSettings(locale: Locale('en')),
      );

      await container
          .read(appSettingsControllerProvider.notifier)
          .setLocale(null);

      expect(container.read(appSettingsControllerProvider).locale, isNull);
      verify(() => store.remove(PreferenceKeys.locale)).called(1);
    });

    test('does not persist when value is unchanged', () async {
      final container = makeContainer();

      await container
          .read(appSettingsControllerProvider.notifier)
          .setThemeMode(ThemeMode.system);

      verifyNever(() => store.setString(any(), any()));
    });
  });
}
