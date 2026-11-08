import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes.dart';
import '../services/auth_service.dart';
import 'feedback.dart';

/// Pede confirmação, termina a sessão e volta ao login limpando a pilha
/// de navegação (o botão "voltar" já não regressa à área autenticada).
Future<void> confirmLogout(BuildContext context) async {
  final confirmed = await showConfirmDialog(
    context,
    title: 'Terminar sessão',
    message: 'Tem a certeza que pretende terminar a sessão?',
    confirmLabel: 'Terminar',
  );
  if (!confirmed || !context.mounted) return;

  final navigator = Navigator.of(context);
  await context.read<AuthService>().logout();
  navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
}

/// Abre o formulário de nova subscrição.
Future<void> openNewSubscription(BuildContext context) async {
  final created = await Navigator.pushNamed(context, AppRoutes.form);
  if (created == true && context.mounted) {
    showAppSnack(context, 'Subscrição adicionada.');
  }
}
