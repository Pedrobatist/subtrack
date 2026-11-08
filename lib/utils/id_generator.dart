import 'dart:math';

final _random = Random();

/// Gera um identificador único simples (tempo em microssegundos + aleatório).
/// Suficiente para dados locais; na Milestone 2 o Firebase gera os seus ids.
String generateId() =>
    '${DateTime.now().microsecondsSinceEpoch}${_random.nextInt(100000)}';
