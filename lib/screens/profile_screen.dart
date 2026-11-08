import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import '../services/settings_controller.dart';
import '../services/subscription_repository.dart';
import '../utils/feedback.dart';
import '../utils/formatters.dart';
import '../utils/session_actions.dart';
import '../widgets/common.dart';

/// Dados da conta, preferências (tema) e gestão dos dados locais.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _loadDemo(BuildContext context, String userId) async {
    final count =
        await context.read<SubscriptionRepository>().seedDemo(userId);
    if (context.mounted) {
      showAppSnack(context, '$count subscrições de exemplo adicionadas.');
    }
  }

  Future<void> _deleteAll(BuildContext context, String userId) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Apagar todas as subscrições',
      message: 'Todas as suas subscrições serão removidas deste dispositivo. '
          'Esta ação não pode ser desfeita.',
      confirmLabel: 'Apagar tudo',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await context.read<SubscriptionRepository>().deleteAllForUser(userId);
    if (context.mounted) showAppSnack(context, 'Subscrições apagadas.');
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    if (user == null) return const SizedBox.shrink();
    final settings = context.watch<SettingsController>();
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: ResponsiveCenter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      child: Text(user.initial,
                          style: theme.textTheme.headlineSmall),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name, style: theme.textTheme.titleLarge),
                          Text(user.email, style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 4),
                          Text('Membro desde ${Fmt.date(user.createdAt)}',
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SectionTitle('Aparência'),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto),
                    label: Text('Sistema')),
                ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_outlined),
                    label: Text('Claro')),
                ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_outlined),
                    label: Text('Escuro')),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (modes) => settings.setThemeMode(modes.first),
            ),
            const SectionTitle('Dados'),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.auto_awesome_outlined),
                    title: const Text('Carregar dados de demonstração'),
                    subtitle: const Text('Adiciona subscrições de exemplo.'),
                    onTap: () => _loadDemo(context, user.id),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.delete_sweep_outlined,
                        color: theme.colorScheme.error),
                    title: Text('Apagar todas as subscrições',
                        style: TextStyle(color: theme.colorScheme.error)),
                    onTap: () => _deleteAll(context, user.id),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => confirmLogout(context),
              icon: const Icon(Icons.logout),
              label: const Text('Terminar sessão'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'SubTrack 1.0.0 · Os dados ficam guardados neste dispositivo.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
