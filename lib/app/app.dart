import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/l10n/generated/app_localizations.dart';
import '../core/location/location_service.dart';
import '../core/theme/app_theme.dart';
import '../demo/data/in_memory_demo_repository.dart';
import '../demo/state/demo_controller.dart';
import 'app_settings.dart';
import 'routes.dart';

/// Root of the AutoTeil presentation demo.
class AutoTeilDemoApp extends StatefulWidget {
  const AutoTeilDemoApp({
    super.key,
    this.demoController,
    this.settings,
    this.locationService,
    this.mapNetworkTiles = true,
  });

  /// Injectable for tests; created with fresh seed data when omitted.
  final DemoController? demoController;
  final AppSettingsController? settings;

  /// Device location for the map view; `geolocator` when omitted.
  final LocationService? locationService;

  /// Whether the map downloads OpenStreetMap tiles (off in widget tests).
  final bool mapNetworkTiles;

  @override
  State<AutoTeilDemoApp> createState() => _AutoTeilDemoAppState();
}

class _AutoTeilDemoAppState extends State<AutoTeilDemoApp> {
  late final DemoController _demo =
      widget.demoController ?? DemoController(InMemoryDemoRepository());
  late final AppSettingsController _settings =
      widget.settings ?? AppSettingsController();
  late final SessionLocation _location = SessionLocation(
    widget.locationService ?? const GeolocatorLocationService(),
  );

  @override
  void dispose() {
    if (widget.demoController == null) _demo.dispose();
    if (widget.settings == null) _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MapEnvironment(
      location: _location,
      networkTiles: widget.mapNetworkTiles,
      child: AppSettingsScope(
        controller: _settings,
        child: DemoScope(
          controller: _demo,
          child: ListenableBuilder(
            listenable: _settings,
            builder: (context, _) {
              final locale = _settings.locale;
              return MaterialApp(
                onGenerateTitle: (context) =>
                    AppLocalizations.of(context).appTitle,
                debugShowCheckedModeBanner: false,
                locale: locale,
                supportedLocales: AppSettingsController.supportedLocales,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                theme: AppTheme.light(locale),
                darkTheme: AppTheme.dark(locale),
                themeMode: _settings.themeMode,
                initialRoute: AppRoutes.roleSelector,
                onGenerateRoute: AppRoutes.onGenerateRoute,
              );
            },
          ),
        ),
      ),
    );
  }
}
