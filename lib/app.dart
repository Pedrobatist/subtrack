import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'routes.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/settings_controller.dart';
import 'theme.dart';

/// Widget raiz: tema (claro/escuro), idioma pt-PT e rotas.
class SubTrackApp extends StatelessWidget {
  const SubTrackApp({super.key, required this.startLoggedIn});

  /// Decidido uma única vez no arranque: com sessão guardada a app abre
  /// diretamente no ecrã principal.
  final bool startLoggedIn;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    return MaterialApp(
      title: 'SubTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: const Locale('pt', 'PT'),
      supportedLocales: const [Locale('pt', 'PT')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: startLoggedIn ? const HomeScreen() : const LoginScreen(),
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
