import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/auth_service.dart';
import 'services/settings_controller.dart';
import 'services/storage_service.dart';
import 'services/subscription_repository.dart';

/// Ponto de entrada: inicializa a persistência, recupera a sessão e
/// disponibiliza os serviços a toda a árvore de widgets via Provider.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_PT');
  await StorageService.init();

  final repository = SubscriptionRepository();
  final auth = AuthService();
  await auth.ensureDemoAccount(repository); // só no primeiro arranque
  auth.restoreSession(); // manutenção da sessão entre arranques

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: repository),
        ChangeNotifierProvider(create: (_) => SettingsController()),
      ],
      child: SubTrackApp(startLoggedIn: auth.isLoggedIn),
    ),
  );
}
