import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../utils/id_generator.dart';
import 'storage_service.dart';
import 'subscription_repository.dart';

/// Registo, login e sessão — tudo local nesta Milestone (sem Firebase).
///
/// A sessão é mantida guardando o id do utilizador na box `settings`.
/// Ao abrir a app, [restoreSession] volta a autenticar esse utilizador.
/// Se o utilizador desmarcar "Manter sessão iniciada", a sessão só dura
/// enquanto a app estiver aberta.
class AuthService extends ChangeNotifier {
  static const _sessionKey = 'session_user_id';

  /// Credenciais da conta criada automaticamente no primeiro arranque,
  /// para facilitar a demonstração ao docente.
  static const demoEmail = 'demo@subtrack.pt';
  static const demoPassword = 'demo1234';

  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  /// Recupera a sessão guardada (chamado no arranque da app).
  void restoreSession() {
    final userId = StorageService.settings.get(_sessionKey) as String?;
    if (userId == null) return;
    final raw = StorageService.users.get(userId);
    if (raw is Map) {
      _currentUser = AppUser.fromMap(raw);
    } else {
      // A conta já não existe: limpar a sessão inválida.
      StorageService.settings.delete(_sessionKey);
    }
  }

  /// Cria um novo utilizador. Devolve uma mensagem de erro ou null em caso
  /// de sucesso.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_findByEmail(normalizedEmail) != null) {
      return 'Já existe uma conta com este email.';
    }
    final user = AppUser(
      id: generateId(),
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: _hash(normalizedEmail, password),
      createdAt: DateTime.now(),
    );
    await StorageService.users.put(user.id, user.toMap());
    return null;
  }

  /// Valida as credenciais. Devolve uma mensagem de erro ou null.
  Future<String?> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final user = _findByEmail(normalizedEmail);
    // Mensagem genérica para não revelar se o email existe.
    if (user == null || user.passwordHash != _hash(normalizedEmail, password)) {
      return 'Email ou palavra-passe incorretos.';
    }
    _currentUser = user;
    if (rememberMe) {
      await StorageService.settings.put(_sessionKey, user.id);
    } else {
      await StorageService.settings.delete(_sessionKey);
    }
    notifyListeners();
    return null;
  }

  /// Termina a sessão e apaga-a do armazenamento.
  Future<void> logout() async {
    await StorageService.settings.delete(_sessionKey);
    _currentUser = null;
    notifyListeners();
  }

  /// Cria a conta demo com dados de exemplo apenas no primeiro arranque
  /// (quando ainda não existe nenhum utilizador).
  Future<void> ensureDemoAccount(SubscriptionRepository repository) async {
    if (StorageService.users.isNotEmpty) return;
    final user = AppUser(
      id: generateId(),
      name: 'Utilizador Demo',
      email: demoEmail,
      passwordHash: _hash(demoEmail, demoPassword),
      createdAt: DateTime.now(),
    );
    await StorageService.users.put(user.id, user.toMap());
    await repository.seedDemo(user.id);
  }

  AppUser? _findByEmail(String email) {
    for (final raw in StorageService.users.values) {
      if (raw is Map && raw['email'] == email) return AppUser.fromMap(raw);
    }
    return null;
  }

  /// Hash SHA-256 com o email como "sal", para que duas contas com a mesma
  /// palavra-passe não tenham o mesmo hash.
  String _hash(String email, String password) =>
      sha256.convert(utf8.encode('$email::$password')).toString();
}
