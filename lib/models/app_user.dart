/// Conta de utilizador guardada localmente.
///
/// A palavra-passe nunca é guardada: só o seu hash SHA-256 ([passwordHash]).
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
  });

  final String id;
  final String name;

  /// Guardado sempre em minúsculas para o login não depender de maiúsculas.
  final String email;
  final String passwordHash;
  final DateTime createdAt;

  /// Inicial usada no avatar.
  String get initial => name.isEmpty ? '?' : name.trim()[0].toUpperCase();

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory AppUser.fromMap(Map<dynamic, dynamic> map) {
    return AppUser(
      id: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      passwordHash: map['passwordHash'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }
}
