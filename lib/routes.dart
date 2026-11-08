import 'package:flutter/material.dart';

import 'models/subscription.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/subscription_detail_screen.dart';
import 'screens/subscription_form_screen.dart';

/// Rotas nomeadas da aplicação, centralizadas num único sítio.
///
/// Usar sempre estas constantes em vez de escrever o nome da rota à mão:
/// `Navigator.pushNamed(context, AppRoutes.detail, arguments: id)`.
class AppRoutes {
  AppRoutes._();

  static const login = '/login';
  static const register = '/register';
  static const home = '/home';

  /// Argumento opcional: [Subscription] a editar (null = criar nova).
  static const form = '/subscription/form';

  /// Argumento obrigatório: id da subscrição (String).
  static const detail = '/subscription/detail';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return _page(const LoginScreen(), settings);
      case register:
        return _page(const RegisterScreen(), settings);
      case home:
        return _page(const HomeScreen(), settings);
      case form:
        return _page(
          SubscriptionFormScreen(existing: settings.arguments as Subscription?),
          settings,
        );
      case detail:
        return _page(
          SubscriptionDetailScreen(subscriptionId: settings.arguments as String),
          settings,
        );
      default:
        return _page(const LoginScreen(), settings);
    }
  }

  static MaterialPageRoute<dynamic> _page(Widget page, RouteSettings settings) =>
      MaterialPageRoute(builder: (_) => page, settings: settings);
}
