import 'package:intl/intl.dart';

/// Formatação de valores para português de Portugal.
/// Requer `initializeDateFormatting('pt_PT')` no main().
class Fmt {
  Fmt._();

  static final _money = NumberFormat.currency(locale: 'pt_PT', symbol: '€');
  static final _date = DateFormat('dd/MM/yyyy', 'pt_PT');
  static final _shortDate = DateFormat('d MMM', 'pt_PT');

  /// 12.5 -> "12,50 €"
  static String money(double value) => _money.format(value);

  /// 2026-11-07 -> "07/11/2026"
  static String date(DateTime date) => _date.format(date);

  /// 2026-11-07 -> "7 nov."
  static String shortDate(DateTime date) => _shortDate.format(date);

  /// Texto amigável para os dias que faltam até à cobrança.
  static String dueLabel(int days) {
    if (days <= 0) return 'Hoje';
    if (days == 1) return 'Amanhã';
    return 'Daqui a $days dias';
  }
}
