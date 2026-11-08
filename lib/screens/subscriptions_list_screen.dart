import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subscription.dart';
import '../models/subscription_category.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/subscription_repository.dart';
import '../utils/feedback.dart';
import '../utils/formatters.dart';
import '../utils/session_actions.dart';
import '../widgets/common.dart';
import '../widgets/subscription_card.dart';

/// Critérios de ordenação disponíveis na listagem.
enum _SortBy {
  nextBilling('Próxima cobrança'),
  priceDesc('Custo mensal (maior)'),
  name('Nome (A-Z)');

  const _SortBy(this.label);
  final String label;
}

/// Listagem dinâmica das subscrições do utilizador com resumo,
/// pesquisa, filtro por categoria e ordenação.
///
/// Remoção: deslizar o cartão para a esquerda (com opção "Anular")
/// ou através do ecrã de detalhe.
class SubscriptionsListScreen extends StatefulWidget {
  const SubscriptionsListScreen({super.key});

  @override
  State<SubscriptionsListScreen> createState() =>
      _SubscriptionsListScreenState();
}

class _SubscriptionsListScreenState extends State<SubscriptionsListScreen> {
  final _search = TextEditingController();
  String _query = '';
  SubscriptionCategory? _category; // null = todas
  _SortBy _sortBy = _SortBy.nextBilling;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Aplica pesquisa, filtro e ordenação à lista completa.
  List<Subscription> _visible(List<Subscription> all) {
    final query = _query.trim().toLowerCase();
    final result = all.where((s) {
      final matchesQuery = query.isEmpty ||
          s.name.toLowerCase().contains(query) ||
          s.notes.toLowerCase().contains(query);
      final matchesCategory = _category == null || s.category == _category;
      return matchesQuery && matchesCategory;
    }).toList();

    result.sort((a, b) {
      // As pausadas ficam sempre no fim.
      if (a.active != b.active) return a.active ? -1 : 1;
      switch (_sortBy) {
        case _SortBy.nextBilling:
          return a.upcomingBillingDate.compareTo(b.upcomingBillingDate);
        case _SortBy.priceDesc:
          return b.monthlyCost.compareTo(a.monthlyCost);
        case _SortBy.name:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
    });
    return result;
  }

  Future<void> _delete(Subscription s) async {
    final repo = context.read<SubscriptionRepository>();
    await repo.delete(s.id);
    if (!mounted) return;
    showAppSnack(
      context,
      '"${s.name}" removida.',
      action: SnackBarAction(label: 'Anular', onPressed: () => repo.save(s)),
    );
  }

  void _openDetail(Subscription s) =>
      Navigator.pushNamed(context, AppRoutes.detail, arguments: s.id);

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().currentUser;
    if (user == null) return const SizedBox.shrink(); // durante o logout

    final all = context.watch<SubscriptionRepository>().forUser(user.id);
    final active = all.where((s) => s.active).toList();
    final monthlyTotal = active.fold<double>(0, (sum, s) => sum + s.monthlyCost);
    final items = _visible(all);
    final usedCategories = all.map((s) => s.category).toSet();

    return LayoutBuilder(
      builder: (context, constraints) {
        // Número de colunas consoante a largura disponível.
        final columns = constraints.maxWidth >= 1100
            ? 3
            : constraints.maxWidth >= 700
                ? 2
                : 1;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _Header(
                monthlyTotal: monthlyTotal,
                activeCount: active.length,
                totalCount: all.length,
                searchController: _search,
                onSearch: (v) => setState(() => _query = v),
                categories: SubscriptionCategory.values
                    .where(usedCategories.contains)
                    .toList(),
                selectedCategory: _category,
                onCategory: (c) => setState(() => _category = c),
                sortBy: _sortBy,
                onSort: (s) => setState(() => _sortBy = s),
              ),
            ),
            if (all.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.subscriptions_outlined,
                  title: 'Ainda não tem subscrições',
                  message: 'Adicione a primeira para começar a controlar '
                      'os seus gastos mensais.',
                  actionLabel: 'Adicionar subscrição',
                  onAction: () => openNewSubscription(context),
                ),
              )
            else if (items.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.search_off,
                  title: 'Sem resultados',
                  message: 'Nenhuma subscrição corresponde à pesquisa ou '
                      'ao filtro escolhido.',
                ),
              )
            else if (columns == 1)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                sliver: SliverList.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => _dismissible(items[i]),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisExtent: 80,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) => _dismissible(items[i]),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Cartão que pode ser deslizado para a esquerda para remover.
  Widget _dismissible(Subscription s) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(s.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => _delete(s),
      child: SubscriptionCard(subscription: s, onTap: () => _openDetail(s)),
    );
  }
}

/// Resumo de gastos + pesquisa + filtros, no topo da listagem.
class _Header extends StatelessWidget {
  const _Header({
    required this.monthlyTotal,
    required this.activeCount,
    required this.totalCount,
    required this.searchController,
    required this.onSearch,
    required this.categories,
    required this.selectedCategory,
    required this.onCategory,
    required this.sortBy,
    required this.onSort,
  });

  final double monthlyTotal;
  final int activeCount;
  final int totalCount;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final List<SubscriptionCategory> categories;
  final SubscriptionCategory? selectedCategory;
  final ValueChanged<SubscriptionCategory?> onCategory;
  final _SortBy sortBy;
  final ValueChanged<_SortBy> onSort;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Gasto mensal',
                  value: Fmt.money(monthlyTotal),
                  icon: Icons.euro,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Ativas',
                  value: '$activeCount de $totalCount',
                  icon: Icons.check_circle_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  onChanged: onSearch,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Pesquisar subscrições',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpar',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              searchController.clear();
                              onSearch('');
                            },
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              PopupMenuButton<_SortBy>(
                tooltip: 'Ordenar',
                icon: const Icon(Icons.sort),
                initialValue: sortBy,
                onSelected: onSort,
                itemBuilder: (_) => [
                  for (final option in _SortBy.values)
                    CheckedPopupMenuItem(
                      value: option,
                      checked: option == sortBy,
                      child: Text(option.label),
                    ),
                ],
              ),
            ],
          ),
          if (categories.length > 1) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Todas'),
                    selected: selectedCategory == null,
                    onSelected: (_) => onCategory(null),
                  ),
                  for (final c in categories) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      avatar: Icon(c.icon, size: 18, color: c.color),
                      label: Text(c.label),
                      selected: selectedCategory == c,
                      onSelected: (selected) => onCategory(selected ? c : null),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
