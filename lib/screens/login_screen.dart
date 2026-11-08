import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes.dart';
import '../services/auth_service.dart';
import '../utils/feedback.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';

/// Ecrã de início de sessão.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _rememberMe = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final error = await context.read<AuthService>().login(
          email: _email.text,
          password: _password.text,
          rememberMe: _rememberMe,
        );

    if (!mounted) return;
    setState(() => _loading = false);

    if (error != null) {
      showAppSnack(context, error, error: true);
      return;
    }
    // Remove o login da pilha para o "voltar" não regressar a este ecrã.
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
  }

  Future<void> _openRegister() async {
    // O registo devolve o email criado para pré-preencher o campo.
    final email = await Navigator.pushNamed(context, AppRoutes.register);
    if (email is String && mounted) {
      setState(() {
        _email.text = email;
        _password.clear();
      });
    }
  }

  void _useDemoAccount() {
    setState(() {
      _email.text = AuthService.demoEmail;
      _password.text = AuthService.demoPassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ResponsiveCenter(
              maxWidth: 420,
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(Icons.subscriptions_rounded,
                          size: 64, color: theme.colorScheme.primary),
                      const SizedBox(height: 12),
                      Text('SubTrack',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        'Controle todas as suas subscrições num só lugar.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 32),
                      AppTextField(
                        controller: _email,
                        label: 'Email',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        validator: Validators.email,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _password,
                        label: 'Palavra-passe',
                        icon: Icons.lock_outline,
                        obscure: true,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        validator: Validators.requiredPassword,
                        onSubmitted: (_) => _submit(),
                      ),
                      CheckboxListTile(
                        value: _rememberMe,
                        onChanged: (v) => setState(() => _rememberMe = v ?? true),
                        title: const Text('Manter sessão iniciada'),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 8),
                      PrimaryButton(
                        label: 'Entrar',
                        icon: Icons.login,
                        loading: _loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _openRegister,
                        child: const Text('Ainda não tem conta? Criar conta'),
                      ),
                      const SizedBox(height: 16),
                      // Atalho para a demonstração da app.
                      Card(
                        margin: EdgeInsets.zero,
                        color: theme.colorScheme.secondaryContainer,
                        child: ListTile(
                          leading: const Icon(Icons.info_outline),
                          title: const Text('Conta de demonstração'),
                          subtitle: const Text(
                              '${AuthService.demoEmail} · ${AuthService.demoPassword}'),
                          trailing: TextButton(
                            onPressed: _useDemoAccount,
                            child: const Text('Usar'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
