import '../models/billing_cycle.dart';
import '../models/subscription.dart';
import '../models/subscription_category.dart';
import '../utils/id_generator.dart';

/// Dados de demonstração usados na conta demo e no botão
/// "Carregar dados de demonstração" do Perfil.
///
/// As datas são relativas a hoje para que haja sempre cobranças próximas.
List<Subscription> buildDemoSubscriptions(String userId) {
  final now = DateTime.now();
  DateTime inDays(int days) => DateTime(now.year, now.month, now.day + days);

  Subscription make(
    String name,
    double price,
    BillingCycle cycle,
    SubscriptionCategory category,
    int dueInDays, {
    String notes = '',
    bool active = true,
  }) {
    return Subscription(
      id: generateId(),
      userId: userId,
      name: name,
      price: price,
      cycle: cycle,
      category: category,
      nextBillingDate: inDays(dueInDays),
      notes: notes,
      active: active,
      createdAt: now,
    );
  }

  return [
    make('Netflix', 13.99, BillingCycle.monthly, SubscriptionCategory.streaming,
        2,
        notes: 'Plano Standard, partilhado com a família.'),
    make('Spotify', 7.99, BillingCycle.monthly, SubscriptionCategory.music, 5),
    make('Ginásio', 29.90, BillingCycle.monthly, SubscriptionCategory.fitness,
        12,
        notes: 'Fidelização até junho.'),
    make('iCloud+ 50 GB', 0.99, BillingCycle.monthly,
        SubscriptionCategory.cloud, 18),
    make('Canva Pro', 109.99, BillingCycle.yearly,
        SubscriptionCategory.software, 64),
    make('Xbox Game Pass', 12.99, BillingCycle.monthly,
        SubscriptionCategory.gaming, 9),
    make('Jornal digital', 24.90, BillingCycle.quarterly,
        SubscriptionCategory.news, 27),
    make('Disney+', 5.99, BillingCycle.monthly, SubscriptionCategory.streaming,
        20,
        notes: 'Pausada até à próxima temporada.', active: false),
  ];
}
