import 'package:material_ui/material_ui.dart';

/// Tokens de cor do SorteiaTime (docs/DESIGN.md, seção 3).
///
/// Telas, PDF e planilha usam só estes tokens. Nunca use hex solto.
abstract final class AppColors {
  // Marca (da logo)
  static const brandGreen = Color(0xFF1ED31E);
  static const brandLime = Color(0xFF9EF01A);
  static const brandGreenDark = Color(0xFF0A7A16);
  static const brandYellow = Color(0xFFFFD60A);
  static const brandOrange = Color(0xFFFFA302);
  static const brandOrangeDark = Color(0xFFE05A00);
  static const brandSilver = Color(0xFFD7D9DB);
  static const brandWhite = Color(0xFFF5F6F7);

  // Fundos e superfícies (tema escuro)
  static const bg = Color(0xFF070B08);
  static const surface = Color(0xFF111A13);
  static const surfaceRaised = Color(0xFF1A261C);
  static const border = Color(0xFF24352A);
  static const textPrimary = Color(0xFFF5F6F7);
  static const textSecondary = Color(0xFF9AA59D);
  static const textDisabled = Color(0xFF5A665D);

  /// Texto sobre botões `brandGreen`.
  static const onBrandGreen = Color(0xFF04140A);

  // Estados
  static const success = Color(0xFF23845B);
  static const info = Color(0xFF3478C7);
  static const danger = Color(0xFFD94B4B);
  static const warning = Color(0xFFC9930F);
  static const cardYellow = Color(0xFFFFD60A);
  static const cardRed = Color(0xFFE5383B);

  // Cores claras do PDF e da planilha (do modelo.pdf)
  static const docText = Color(0xFF202A33);
  static const docTextMuted = Color(0xFF687580);
  static const docHeaderBg = Color(0xFFF5F7F9);
  static const docZebra = Color(0xFFF7F8FA);
  static const docBorder = Color(0xFFDCE3E8);
  static const docEmpty = Color(0xFFB0B8BF);

  /// Faltas nos destaques do PDF (sobre fundo escuro) — DESIGN 7.8.
  static const docAbsentOnDark = Color(0xFFFF8A8A);

  /// Fundo de "mais faltas" na aba Resumo da planilha — DESIGN 7.9.
  static const docAbsentTint = Color(0xFFFFE3E3);
}
