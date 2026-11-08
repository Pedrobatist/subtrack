import 'package:flutter/material.dart';

/// Categorias disponíveis para agrupar as subscrições.
/// Cada categoria tem um nome, um ícone e uma cor usados na interface.
enum SubscriptionCategory {
  streaming('Streaming', Icons.live_tv, Color(0xFFE53935)),
  music('Música', Icons.music_note, Color(0xFF1DB954)),
  software('Software', Icons.code, Color(0xFF1E88E5)),
  cloud('Cloud', Icons.cloud_outlined, Color(0xFF00ACC1)),
  gaming('Jogos', Icons.sports_esports, Color(0xFF8E24AA)),
  fitness('Ginásio / Saúde', Icons.fitness_center, Color(0xFFFB8C00)),
  news('Notícias / Leitura', Icons.menu_book, Color(0xFF6D4C41)),
  other('Outros', Icons.category_outlined, Color(0xFF757575));

  const SubscriptionCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}
