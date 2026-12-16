import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/app/theme/app_theme.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';

extension PumpApp on WidgetTester {
  /// Bọc [widget] trong MaterialApp có theme, l10n và ProviderScope như app
  /// thật, để widget test dùng được `context.l10n`, `context.spacing`...
  Future<void> pumpApp(
    Widget widget, {
    List<Override> overrides = const [],
    Locale locale = const Locale('en'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    return pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          locale: locale,
          supportedLocales: supportedAppLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(body: widget),
        ),
      ),
    );
  }
}
