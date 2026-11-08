import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../models/subscription.dart';
import 'demo_data.dart';
import 'storage_service.dart';

/// Operações CRUD sobre as subscrições, gravadas no Hive.
///
/// Estende [ChangeNotifier] para que os ecrãs que usam
/// `context.watch<SubscriptionRepository>()` se atualizem sozinhos
/// sempre que algo é criado, editado ou removido.
class SubscriptionRepository extends ChangeNotifier {
  Box get _box => StorageService.subscriptions;

  /// Lista todas as subscrições de um utilizador.
  List<Subscription> forUser(String userId) {
    return _box.values
        .whereType<Map>()
        .map(Subscription.fromMap)
        .where((s) => s.userId == userId)
        .toList();
  }

  /// Procura uma subscrição pelo id (devolve null se já foi removida).
  Subscription? byId(String id) {
    final raw = _box.get(id);
    return raw is Map ? Subscription.fromMap(raw) : null;
  }

  /// Cria ou atualiza (o id é a chave no Hive).
  Future<void> save(Subscription subscription) async {
    await _box.put(subscription.id, subscription.toMap());
    notifyListeners();
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

  /// Remove todas as subscrições do utilizador (opção no Perfil).
  Future<void> deleteAllForUser(String userId) async {
    final keys = _box.keys.where((key) {
      final raw = _box.get(key);
      return raw is Map && raw['userId'] == userId;
    }).toList();
    await _box.deleteAll(keys);
    notifyListeners();
  }

  /// Adiciona um conjunto de subscrições de exemplo. Devolve quantas criou.
  Future<int> seedDemo(String userId) async {
    final items = buildDemoSubscriptions(userId);
    for (final s in items) {
      await _box.put(s.id, s.toMap());
    }
    notifyListeners();
    return items.length;
  }
}
