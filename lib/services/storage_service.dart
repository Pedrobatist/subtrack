import 'package:hive_flutter/hive_flutter.dart';

/// Ponto único de acesso à persistência local (Hive).
///
/// Os dados são guardados em três "boxes" que sobrevivem ao reinício da app:
/// - [users]: contas registadas;
/// - [subscriptions]: subscrições de todos os utilizadores (filtradas por id);
/// - [settings]: sessão ativa e preferências (tema).
///
/// Na Milestone 2 este serviço pode ser substituído/complementado pelo
/// Firebase sem alterar os ecrãs.
class StorageService {
  StorageService._();

  static const _usersBox = 'users';
  static const _subscriptionsBox = 'subscriptions';
  static const _settingsBox = 'settings';

  /// Deve ser chamado uma vez no `main()`, antes do `runApp`.
  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(_usersBox),
      Hive.openBox(_subscriptionsBox),
      Hive.openBox(_settingsBox),
    ]);
  }

  static Box get users => Hive.box(_usersBox);
  static Box get subscriptions => Hive.box(_subscriptionsBox);
  static Box get settings => Hive.box(_settingsBox);
}
