import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subscription.dart';
import '../models/subscription_category.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/subscription_repository.dart';
import '../utils/formatters.dart';
import '../widgets/category_avatar.dart';
import '../widgets/common.dart';

/// Estatísticas: totais, gasto por categoria e cobranças dos próximos
/// 30 dias. Considera apenas as subscrições ativas.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    if (user == null) return const SizedBox.shrink();

    final active = context
        .watch<SubscriptionRepository>()
        .forUser(user.id)
        .where((s) => s.active)
        .toList();

    if (active.isEmpty) {
      return const EmptyState(
        icon: Icons.insights_outlined,
        title: 'Sem dados para mostrar',
        message: 'Adicione subscrições ativas para ver aqui os seus gastos.',
      );
    }

    final monthly = active.fold<double>(0, (sum, s) => sum + s.monthlyCost);

    // Soma do custo mensal por categoria, ordenada do maior para o menor.
    final byCategory = <SubscriptionCategory, double>{};
    for (final s in active) {
      byCategory.update(s.category, (v) => v + s.monthlyCost,
          ifAbsent: () => s.monthlyCost);
    }
    final categoryEntries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Cobranças dos próximos 30 dias.
    final upcoming = active.where((s) => s.daysUntilBilling <= 30).toList()
      ..sort((a, b) => a.upcomingBillingDate.compareTo(b.upcomingBillingDate));
    final upcomingTotal = upcoming.fold<double>(0, (sum, s) => sum + s.price);

    final summaryCards = [
      StatCard(label: 'Por mês', value: Fmt.money(monthly), icon: Icons.euro),
      StatCard(
          label: 'Por ano',
          value: Fmt.money(monthly * 12),
          icon: Icons.calendar_today),
      StatCard(
          label: 'Média por subscrição',
          value: Fmt.money(monthly / active.length),
          icon: Icons.functions),
      StatCard(
          label: 'A pagar em 30 dias',
          value: Fmt.money(upcomingTotal),
          icon: Icons.schedule),
    ];

    final categories = Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            for (final e in categoryEntries)
              _CategoryRow(category: e.key, value: e.value, total: monthly),
          ],
        ),
      ),
    );

    final upcomingList = upcoming.isEmpty
        ? const Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.check_circle_outline),
              title: Text('Nenhuma cobrança nos próximos 30 dias.'),
            ),
          )
        : Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final s in upcoming) _UpcomingTile(subscription: s),
              ],
            ),
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        // Resumo em grelha: 2 colunas no telemóvel, 4 em ecrãs largos.
        final columns = constraints.maxWidth >= 700 ? 4 : 2;
        final contentWidth =
            (constraints.maxWidth > 1100 ? 1100 : constraints.maxWidth) - 32;
        final cardWidth =
            ((contentWidth - 12 * (columns - 1)) / columns).floorToDouble();
        final summary = Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final card in summaryCards)
              SizedBox(width: cardWidth, child: card),
          ],
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  summary,
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SectionTitle('Gasto mensal por categoria'),
                              categories,
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SectionTitle('Próximos 30 dias'),
                              upcomingList,
                            ],
                          ),
                        ),
                      ],
                    )
                  else ...[
                    const SectionTitle('Gasto mensal por categoria'),
                    categories,
                    const SectionTitle('Próximos 30 dias'),
                    upcomingList,
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.value,
    required this.total,
  });

  final SubscriptionCategory category;
  final double value;
  final double total;

  @override
  Widget build(BuildContext context) {
    final share = total == 0 ? 0.0 : value / total;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          CategoryAvatar(category: category, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                        child: Text(category.label,
                            style: theme.textTheme.bodyMedium)),
                    Text(
                      '${Fmt.money(value)} · ${(share * 100).round()}%',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: share,
                    minHeight: 8,
                    color: category.color,
                    backgroundColor: category.color.withAlpha(36),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingTile extends StatelessWidget {
  const _UpcomingTile({required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    return ListTile(
      leading: CategoryAvatar(category: s.category, size: 36),
      title: Text(s.name),
      subtitle: Text(
          '${Fmt.shortDate(s.upcomingBillingDate)} · ${Fmt.dueLabel(s.daysUntilBilling)}'),
      trailing: Text(Fmt.money(s.price),
          style: const TextStyle(fontWeight: FontWeight.bold)),
      onTap: () =>
          Navigator.pushNamed(context, AppRoutes.detail, arguments: s.id),
    );
  }
}
