import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subscription.dart';
import '../routes.dart';
import '../services/subscription_repository.dart';
import '../utils/feedback.dart';
import '../utils/formatters.dart';
import '../widgets/category_avatar.dart';
import '../widgets/common.dart';

/// Consulta de uma subscrição, com ações de editar, pausar/ativar e remover.
///
/// Recebe apenas o id e lê os dados do repositório, por isso mostra sempre
/// a versão mais recente (por exemplo, depois de editar).
class SubscriptionDetailScreen extends StatelessWidget {
  const SubscriptionDetailScreen({super.key, required this.subscriptionId});

  final String subscriptionId;

  Future<void> _edit(BuildContext context, Subscription s) async {
    final saved =
        await Navigator.pushNamed(context, AppRoutes.form, arguments: s);
    if (saved == true && context.mounted) {
      showAppSnack(context, 'Alterações guardadas.');
    }
  }

  Future<void> _delete(BuildContext context, Subscription s) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Remover subscrição',
      message: 'Quer mesmo remover "${s.name}"? Esta ação não pode ser '
          'desfeita.',
      confirmLabel: 'Remover',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final repo = context.read<SubscriptionRepository>();
    // Mostrar a mensagem e sair antes de remover, para este ecrã não
    // chegar a desenhar o estado "não encontrada".
    showAppSnack(context, '"${s.name}" removida.');
    Navigator.pop(context);
    await repo.delete(s.id);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SubscriptionRepository>().byId(subscriptionId);

    if (s == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off,
          title: 'Subscrição não encontrada',
          message: 'Pode ter sido removida.',
        ),
      );
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhe'),
        actions: [
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _edit(context, s),
          ),
          IconButton(
            tooltip: 'Remover',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, s),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ResponsiveCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cabeçalho com nome, categoria e preço.
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CategoryAvatar(category: s.category, size: 72),
                      const SizedBox(height: 12),
                      Text(s.name,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(s.category.label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 16),
                      Text(
                        '${Fmt.money(s.price)} / ${s.cycle.unit}',
                        style: theme.textTheme.titleLarge
                            ?.copyWith(color: theme.colorScheme.primary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    _InfoTile(
                      icon: Icons.event,
                      label: 'Próxima cobrança',
                      value: s.active
                          ? '${Fmt.date(s.upcomingBillingDate)} · '
                              '${Fmt.dueLabel(s.daysUntilBilling)}'
                          : 'Pausada',
                    ),
                    _InfoTile(
                      icon: Icons.repeat,
                      label: 'Periodicidade',
                      value: s.cycle.label,
                    ),
                    _InfoTile(
                      icon: Icons.calendar_view_month,
                      label: 'Custo mensal equivalente',
                      value: Fmt.money(s.monthlyCost),
                    ),
                    _InfoTile(
                      icon: Icons.calendar_today,
                      label: 'Custo anual equivalente',
                      value: Fmt.money(s.yearlyCost),
                    ),
                    _InfoTile(
                      icon: Icons.history,
                      label: 'Registada em',
                      value: Fmt.date(s.createdAt),
                    ),
                    if (s.notes.isNotEmpty)
                      _InfoTile(
                        icon: Icons.notes,
                        label: 'Notas',
                        value: s.notes,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: SwitchListTile(
                  value: s.active,
                  title: const Text('Subscrição ativa'),
                  subtitle: Text(s.active
                      ? 'Conta para os totais e alertas.'
                      : 'Pausada: não conta para os totais.'),
                  onChanged: (value) async {
                    await context
                        .read<SubscriptionRepository>()
                        .save(s.copyWith(active: value));
                    if (context.mounted) {
                      showAppSnack(context,
                          value ? 'Subscrição reativada.' : 'Subscrição pausada.');
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: Theme.of(context).textTheme.bodySmall),
      subtitle: Text(value, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}
