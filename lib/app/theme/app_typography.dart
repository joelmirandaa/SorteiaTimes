import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tipografia do SorteiaTime (docs/DESIGN.md, seção 4).
///
/// Saira Condensed nos títulos (lembra o letreiro da logo) e Inter no texto.
/// As fontes ficam em `assets/fonts/` para o app funcionar offline.
abstract final class AppTypography {
  static const display = 'SairaCondensed';
  static const body = 'Inter';

  static const _tabular = [FontFeature.tabularFigures()];

  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: display,
      fontSize: 40,
      fontWeight: FontWeight.w800,
      height: 1.2,
      color: AppColors.textPrimary,
    ),
    headlineMedium: TextStyle(
      fontFamily: display,
      fontSize: 24,
      fontWeight: FontWeight.w800,
      height: 1.2,
      color: AppColors.textPrimary,
    ),
    titleMedium: TextStyle(
      fontFamily: display,
      fontSize: 18,
      fontWeight: FontWeight.w800,
      height: 1.2,
      color: AppColors.textPrimary,
    ),
    bodyLarge: TextStyle(
      fontFamily: body,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: AppColors.textPrimary,
    ),
    bodyMedium: TextStyle(
      fontFamily: body,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: AppColors.textPrimary,
    ),
    labelLarge: TextStyle(
      fontFamily: body,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.2,
    ),
    labelMedium: TextStyle(
      fontFamily: body,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      height: 1.4,
      color: AppColors.textSecondary,
    ),
    bodySmall: TextStyle(
      fontFamily: body,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: AppColors.textSecondary,
    ),
  );

  /// Números grandes: cronômetro em tela cheia.
  static const timer = TextStyle(
    fontFamily: display,
    fontSize: 96,
    fontWeight: FontWeight.w800,
    fontStyle: FontStyle.italic,
    height: 1,
    fontFeatures: _tabular,
  );

  /// Números em listas (gols, cartões), com algarismos tabulares.
  static const number = TextStyle(
    fontFamily: body,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    fontFeatures: _tabular,
  );
}
