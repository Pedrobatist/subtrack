import 'package:flutter_test/flutter_test.dart';
import 'package:subtrack/models/billing_cycle.dart';
import 'package:subtrack/models/subscription.dart';
import 'package:subtrack/models/subscription_category.dart';
import 'package:subtrack/utils/validators.dart';

/// Testes unitários da lógica que não depende do Hive.
/// Executar com: flutter test
void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('pedro@'), isNotNull);
      expect(Validators.email('pedro@ispgaya.pt'), isNull);
    });

    test('palavra-passe nova exige letras e números', () {
      expect(Validators.newPassword('abc'), isNotNull);
      expect(Validators.newPassword('abcdef'), isNotNull);
      expect(Validators.newPassword('abc123'), isNull);
    });

    test('preço aceita vírgula e rejeita valores inválidos', () {
      expect(Validators.price('9,99'), isNull);
      expect(Validators.price('9.99'), isNull);
      expect(Validators.price('0'), isNotNull);
      expect(Validators.price('1,999'), isNotNull);
      expect(Validators.price('abc'), isNotNull);
    });
  });

  group('Subscription', () {
    Subscription build(double price, BillingCycle cycle, DateTime next) =>
        Subscription(
          id: '1',
          userId: 'u',
          name: 'Teste',
          price: price,
          cycle: cycle,
          category: SubscriptionCategory.other,
          nextBillingDate: next,
          createdAt: DateTime(2026),
        );

    test('custo mensal de uma subscrição anual', () {
      final s = build(120, BillingCycle.yearly, DateTime.now());
      expect(s.monthlyCost, closeTo(10, 0.001));
      expect(s.yearlyCost, closeTo(120, 0.001));
    });

    test('data passada avança para a próxima cobrança', () {
      final past = DateTime.now().subtract(const Duration(days: 40));
      final s = build(5, BillingCycle.monthly, past);
      expect(s.daysUntilBilling, greaterThanOrEqualTo(0));
    });

    test('toMap/fromMap preserva os dados', () {
      final s = build(7.5, BillingCycle.quarterly, DateTime(2026, 12, 1));
      final copy = Subscription.fromMap(s.toMap());
      expect(copy.price, s.price);
      expect(copy.cycle, s.cycle);
      expect(copy.nextBillingDate, s.nextBillingDate);
    });
  });

  test('31 de janeiro + 1 mês = último dia de fevereiro', () {
    expect(BillingCycle.monthly.advance(DateTime(2027, 1, 31)),
        DateTime(2027, 2, 28));
  });
}
