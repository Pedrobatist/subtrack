import 'package:flutter/material.dart';

import 'billing_cycle.dart';
import 'subscription_category.dart';

/// Modelo principal da aplicação: uma subscrição paga pelo utilizador.
///
/// É imutável; as alterações são feitas com [copyWith] e gravadas pelo
/// repositório. É convertido para `Map` ([toMap]/[fromMap]) para ser
/// guardado no Hive sem necessidade de geração de código.
class Subscription {
  const Subscription({
    required this.id,
    required this.userId,
    required this.name,
    required this.price,
    required this.cycle,
    required this.category,
    required this.nextBillingDate,
    required this.createdAt,
    this.notes = '',
    this.active = true,
  });

  final String id;

  /// Dono da subscrição: cada utilizador só vê as suas.
  final String userId;
  final String name;

  /// Preço por ciclo de cobrança, em euros.
  final double price;
  final BillingCycle cycle;
  final SubscriptionCategory category;

  /// Data da próxima cobrança indicada pelo utilizador.
  final DateTime nextBillingDate;
  final String notes;

  /// Subscrições pausadas não contam para os totais.
  final bool active;
  final DateTime createdAt;

  /// Custo mensal equivalente (ex.: 120 €/ano -> 10 €/mês).
  double get monthlyCost => price * cycle.monthlyFactor;

  /// Custo anual equivalente.
  double get yearlyCost => monthlyCost * 12;

  /// Próxima cobrança real: se a data guardada já passou, avança
  /// automaticamente pelos ciclos até chegar a hoje ou a uma data futura.
  DateTime get upcomingBillingDate {
    final today = DateUtils.dateOnly(DateTime.now());
    var date = DateUtils.dateOnly(nextBillingDate);
    var guard = 0; // evita ciclos infinitos com datas inválidas
    while (date.isBefore(today) && guard < 1000) {
      date = cycle.advance(date);
      guard++;
    }
    return date;
  }

  /// Número de dias até à próxima cobrança (0 = hoje).
  int get daysUntilBilling {
    final today = DateUtils.dateOnly(DateTime.now());
    // Arredondar evita erros de uma hora nas mudanças de hora (verão/inverno).
    return (upcomingBillingDate.difference(today).inHours / 24).round();
  }

  Subscription copyWith({
    String? name,
    double? price,
    BillingCycle? cycle,
    SubscriptionCategory? category,
    DateTime? nextBillingDate,
    String? notes,
    bool? active,
  }) {
    return Subscription(
      id: id,
      userId: userId,
      name: name ?? this.name,
      price: price ?? this.price,
      cycle: cycle ?? this.cycle,
      category: category ?? this.category,
      nextBillingDate: nextBillingDate ?? this.nextBillingDate,
      notes: notes ?? this.notes,
      active: active ?? this.active,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'name': name,
        'price': price,
        'cycle': cycle.name,
        'category': category.name,
        'nextBillingDate': nextBillingDate.millisecondsSinceEpoch,
        'notes': notes,
        'active': active,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  /// O Hive devolve `Map<dynamic, dynamic>`, por isso os valores são
  /// convertidos explicitamente.
  factory Subscription.fromMap(Map<dynamic, dynamic> map) {
    return Subscription(
      id: map['id'] as String,
      userId: map['userId'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      cycle: BillingCycle.values.byName(map['cycle'] as String),
      category: SubscriptionCategory.values.byName(map['category'] as String),
      nextBillingDate:
          DateTime.fromMillisecondsSinceEpoch(map['nextBillingDate'] as int),
      notes: (map['notes'] as String?) ?? '',
      active: (map['active'] as bool?) ?? true,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }
}
