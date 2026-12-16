import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/core/storage/key_value_store.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_settings.g.dart';

/// Cài đặt giao diện mà user chọn. `locale == null` nghĩa là theo hệ thống.
@immutable
class AppSettings {
  const new({this.themeMode = ThemeMode.system, this.locale});

  final ThemeMode themeMode;
  final Locale? locale;

  AppSettings copyWith({ThemeMode? themeMode, Locale? Function()? locale}) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: locale != null ? locale() : this.locale,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.locale == locale;

  @override
  int get hashCode => Object.hash(themeMode, locale);
}

/// Đọc/ghi [AppSettings] vào [KeyValueStore].
class AppSettingsStorage {
  const new(this._store);

  final KeyValueStore _store;

  Future<AppSettings> load() async {
    final themeName = await _store.getString(PreferenceKeys.themeMode);
    final languageCode = await _store.getString(PreferenceKeys.locale);

    final themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == themeName,
      orElse: () => ThemeMode.system,
    );
    final locale = supportedAppLocales
        .where((l) => l.languageCode == languageCode)
        .firstOrNull;

    return AppSettings(themeMode: themeMode, locale: locale);
  }

  Future<void> saveThemeMode(ThemeMode mode) =>
      _store.setString(PreferenceKeys.themeMode, mode.name);

  Future<void> saveLocale(Locale? locale) => locale == null
      ? _store.remove(PreferenceKeys.locale)
      : _store.setString(PreferenceKeys.locale, locale.languageCode);
}

@Riverpod(keepAlive: true)
AppSettingsStorage appSettingsStorage(Ref ref) =>
    AppSettingsStorage(ref.watch(keyValueStoreProvider));

/// Cài đặt đọc sẵn trong `bootstrap()` (trước frame đầu tiên) để không bị
/// nháy theme/ngôn ngữ lúc mở app.
@Riverpod(keepAlive: true)
AppSettings initialAppSettings(Ref ref) => const AppSettings();

@Riverpod(keepAlive: true)
class AppSettingsController extends _$AppSettingsController {
  @override
  AppSettings build() => ref.watch(initialAppSettingsProvider);

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.themeMode == mode) return;
    state = state.copyWith(themeMode: mode);
    await ref.read(appSettingsStorageProvider).saveThemeMode(mode);
  }

  Future<void> setLocale(Locale? locale) async {
    if (state.locale == locale) return;
    state = state.copyWith(locale: () => locale);
    await ref.read(appSettingsStorageProvider).saveLocale(locale);
  }
}
