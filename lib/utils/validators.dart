/// Validadores reutilizados pelos formulários.
///
/// Cada função devolve `null` quando o valor é válido ou a mensagem de erro
/// a mostrar por baixo do campo.
class Validators {
  Validators._();

  static final _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)*\.[a-zA-Z]{2,}$');

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Indique o nome.';
    if (v.length < 2) return 'O nome deve ter pelo menos 2 caracteres.';
    if (v.length > 50) return 'O nome não pode ter mais de 50 caracteres.';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Indique o email.';
    if (!_emailRegex.hasMatch(v)) return 'Email inválido (ex.: nome@dominio.pt).';
    return null;
  }

  /// Usado no login: só verifica se foi preenchida.
  static String? requiredPassword(String? value) =>
      (value == null || value.isEmpty) ? 'Indique a palavra-passe.' : null;

  /// Usado no registo: exige uma palavra-passe minimamente segura.
  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Indique a palavra-passe.';
    if (v.length < 6) return 'Use pelo menos 6 caracteres.';
    if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) {
      return 'Use letras e números.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Repita a palavra-passe.';
    if (value != original) return 'As palavras-passe não coincidem.';
    return null;
  }

  /// Converte "12,99" ou "12.99" em 12.99. Devolve null se for inválido.
  static double? parsePrice(String value) =>
      double.tryParse(value.trim().replaceAll(',', '.'));

  static String? price(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Indique o preço.';
    final parsed = parsePrice(v);
    if (parsed == null) return 'Preço inválido (ex.: 9,99).';
    if (parsed <= 0) return 'O preço tem de ser maior que zero.';
    if (parsed > 10000) return 'O preço não pode passar de 10 000 €.';
    if (v.replaceAll(',', '.').contains('.') &&
        v.replaceAll(',', '.').split('.').last.length > 2) {
      return 'Use no máximo 2 casas decimais.';
    }
    return null;
  }
}
