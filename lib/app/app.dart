import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/app/lifecycle/app_lifecycle_observer.dart';
import 'package:mobile_flutter_core/app/notifications/notification_coordinator.dart';
import 'package:mobile_flutter_core/app/notifications/session_effects.dart';
import 'package:mobile_flutter_core/app/router/app_router.dart';
import 'package:mobile_flutter_core/app/settings/app_settings.dart';
import 'package:mobile_flutter_core/app/theme/app_theme.dart';
import 'package:mobile_flutter_core/core/config/flavor_config.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/widgets/offline_banner.dart';

class App extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(flavorConfigProvider);
    final router = ref.watch(appRouterProvider);
    final settings = ref.watch(appSettingsControllerProvider);
    // Sống suốt vòng đời app: user id cho Crashlytics/Analytics, push token.
    ref.watch(sessionEffectsProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => config.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: appLocalizationsDelegates,
      routerConfig: router,
      builder: (context, child) {
        final page = NotificationCoordinator(
          router: router,
          child: AppLifecycleObserver(
            child: OfflineBanner(child: child ?? const SizedBox.shrink()),
          ),
        );
        if (config.flavor.isProduction) return page;
        return Banner(
          message: config.flavor.name.toUpperCase(),
          location: BannerLocation.topEnd,
          child: page,
        );
      },
    );
  }
}
