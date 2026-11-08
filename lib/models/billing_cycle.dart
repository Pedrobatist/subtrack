/// Periodicidade de cobrança de uma subscrição.
///
/// Cada valor sabe converter o seu preço num custo mensal equivalente
/// ([monthlyFactor]) e calcular a data da cobrança seguinte ([advance]).
enum BillingCycle {
  weekly('Semanal', 'semana', 52 / 12),
  monthly('Mensal', 'mês', 1),
  quarterly('Trimestral', 'trimestre', 1 / 3),
  yearly('Anual', 'ano', 1 / 12);

  const BillingCycle(this.label, this.unit, this.monthlyFactor);

  /// Nome apresentado na interface (ex.: "Mensal").
  final String label;

  /// Unidade usada depois do preço (ex.: "12,99 € / mês").
  final String unit;

  /// Multiplicador que converte o preço do ciclo num custo mensal.
  /// Ex.: anual = 1/12, semanal = 52/12.
  final double monthlyFactor;

  /// Devolve a data da cobrança seguinte a partir de [date].
  DateTime advance(DateTime date) {
    switch (this) {
      case BillingCycle.weekly:
        return DateTime(date.year, date.month, date.day + 7);
      case BillingCycle.monthly:
        return _addMonths(date, 1);
      case BillingCycle.quarterly:
        return _addMonths(date, 3);
      case BillingCycle.yearly:
        return _addMonths(date, 12);
    }
  }

  /// Soma meses sem "saltar" para o mês seguinte quando o dia não existe
  /// (ex.: 31 de janeiro + 1 mês = 28/29 de fevereiro).
  static DateTime _addMonths(DateTime date, int months) {
    final target = DateTime(date.year, date.month + months, 1);
    final lastDay = DateTime(target.year, target.month + 1, 0).day;
    final day = date.day > lastDay ? lastDay : date.day;
    return DateTime(target.year, target.month, day);
  }
}
