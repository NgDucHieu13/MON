import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/design/mon_theme.dart';
import '../core/l10n/mon_strings.dart';
import '../features/camera/camera_gateway.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/mon_shell.dart';
import 'mon_routes.dart';
import 'mon_settings.dart';

class MonApp extends StatefulWidget {
  const MonApp({super.key});

  @override
  State<MonApp> createState() => _MonAppState();
}

class _MonAppState extends State<MonApp> {
  final MonSettings _settings = MonSettings();

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'MON – Moments of Mine',
          debugShowCheckedModeBanner: false,
          theme: MonTheme.light(),
          darkTheme: MonTheme.dark(),
          themeMode: _settings.themeMode,
          locale: _settings.locale,
          supportedLocales: MonSettings.supportedLocales,
          localizationsDelegates: const [
            MonStrings.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: MonRoutes.shell,
          routes: {
            MonRoutes.shell: (_) => const MonShell(),
            MonRoutes.settings: (_) => SettingsScreen(settings: _settings),
          },
          onGenerateRoute: (route) {
            if (route.name == MonRoutes.camera) {
              return MaterialPageRoute<void>(
                settings: route,
                fullscreenDialog: true,
                builder: (_) => const CameraGateway(),
              );
            }
            return null;
          },
        );
      },
    );
  }
}
