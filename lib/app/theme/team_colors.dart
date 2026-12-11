import 'package:material_ui/material_ui.dart';

/// Cores das camisas dos times (docs/DESIGN.md, seção 3.2).
enum TeamColor {
  vermelho('Vermelho', Color(0xFFD94B4B), Color(0xFFFFFFFF)),
  amarelo('Amarelo', Color(0xFFE8B52F), Color(0xFFFFFFFF)),
  azul('Azul', Color(0xFF3478C7), Color(0xFFFFFFFF)),
  verde('Verde', Color(0xFF2E9E4F), Color(0xFFFFFFFF)),
  laranja('Laranja', Color(0xFFF08A00), Color(0xFFFFFFFF)),
  roxo('Roxo', Color(0xFF7B4FC9), Color(0xFFFFFFFF)),
  preto('Preto', Color(0xFF202A33), Color(0xFFFFFFFF)),
  branco(
    'Branco',
    Color(0xFFF2F4F6),
    Color(0xFF202A33),
    border: Color(0xFFDCE3E8),
  ),
  colete('Colete', Color(0xFFFF6B1A), Color(0xFFFFFFFF));

  const TeamColor(this.label, this.background, this.foreground, {this.border});

  /// Nome mostrado no app ("Time Amarelo").
  final String label;

  /// Fundo da faixa do time.
  final Color background;

  /// Texto sobre o fundo.
  final Color foreground;

  /// Borda, só para cores claras.
  final Color? border;
}
