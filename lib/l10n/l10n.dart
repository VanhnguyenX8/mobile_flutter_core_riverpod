import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/l10n/gen/app_localizations.dart';

export 'package:mobile_flutter_core/l10n/gen/app_localizations.dart';

/// Locale app hỗ trợ. Thứ tự cũng là thứ tự fallback.
const supportedAppLocales = [Locale('vi'), Locale('en')];

/// Delegates cho MaterialApp. Dùng delegates Material/Cupertino/Widgets từ
/// `material_ui` (không dùng bản của flutter_localizations, vì widget
/// `material_ui` đọc `MaterialLocalizations` của chính nó; xem ADR-0005).
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
