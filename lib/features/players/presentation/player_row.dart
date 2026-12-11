import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../domain/player_stats.dart';
import 'stat_badges.dart';

/// Linha do jogador na aba Jogadores (docs/DESIGN.md, seção 7):
///
/// ```
/// ⭐ Joel Marcel Miranda          PRESENTE
///    ⚽ 2   🟨 1   🟥 0            PIX
/// ```
class PlayerRow extends StatelessWidget {
  const PlayerRow({
    super.key,
    required this.name,
    required this.stats,
    required this.isStar,
    required this.onTap,
    required this.onLongPress,
    required this.onGoal,
    this.isReserve = false,
    this.selecting = false,
  });

  final String name;
  final PlayerStats stats;
  final bool isStar;
  final bool isReserve;

  /// Modo Marcar faltas: a linha vira uma seleção.
  final bool selecting;

  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onGoal;

  @override
  Widget build(BuildContext context) {
    final absent = stats.isAbsent;
    final nameColor = absent ? AppColors.textDisabled : AppColors.textPrimary;

    return Semantics(
      button: true,
      selected: selecting ? absent : null,
      label: _semanticsLabel(),
      excludeSemantics: selecting,
      child: InkWell(
        onTap: onTap,
        onLongPress: selecting ? null : onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 12, 10),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: selecting
                    ? Icon(
                        absent
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        color: absent
                            ? AppColors.danger
                            : AppColors.textSecondary,
                      )
                    : (isStar
                          ? const Icon(
                              Icons.star_rounded,
                              color: AppColors.brandYellow,
                              semanticLabel: 'Craque',
                            )
                          : null),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: nameColor,
                              decoration: absent
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: nameColor,
                            ),
                          ),
                        ),
                        if (isReserve) ...[
                          const SizedBox(width: 6),
                          const StatusTag(
                            label: 'Rodízio',
                            color: AppColors.brandOrange,
                          ),
                        ],
                        const SizedBox(width: 6),
                        PresenceTag(stats.presence),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _GoalButton(
                          goals: stats.goals,
                          enabled: !selecting,
                          dimmed: absent,
                          onTap: onGoal,
                        ),
                        const SizedBox(width: 12),
                        _CardCount(
                          type: CardType.yellow,
                          count: stats.yellowCards,
                        ),
                        const SizedBox(width: 12),
                        _CardCount(type: CardType.red, count: stats.redCards),
                        const Spacer(),
                        PaymentTag(stats.payment),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _semanticsLabel() {
    final parts = [
      if (isStar) 'Craque',
      name,
      if (isReserve) 'rodízio',
      goalsLabel(stats.goals),
      cardsLabel(CardType.yellow, stats.yellowCards),
      cardsLabel(CardType.red, stats.redCards),
      stats.payment.label,
      if (stats.presence != Presence.unmarked) stats.presence.label,
    ];
    return parts.join(', ');
  }
}

/// Toque no ícone de gol soma 1.
class _GoalButton extends StatelessWidget {
  const _GoalButton({
    required this.goals,
    required this.enabled,
    required this.dimmed,
    required this.onTap,
  });

  final int goals;
  final bool enabled;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = goals > 0 && !dimmed
        ? AppColors.brandLime
        : AppColors.textSecondary;
    return Semantics(
      button: true,
      label: 'Somar gol',
      excludeSemantics: true,
      child: Material(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36, minWidth: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sports_soccer_rounded, size: 20, color: color),
                  const SizedBox(width: 6),
                  Text(
                    '$goals',
                    style: AppTypography.number.copyWith(
                      fontSize: 16,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardCount extends StatelessWidget {
  const _CardCount({required this.type, required this.count});

  final CardType type;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CardIcon(type, dimmed: count == 0),
        const SizedBox(width: 5),
        Text(
          '$count',
          style: AppTypography.number.copyWith(
            fontSize: 16,
            color: count > 0 ? AppColors.textPrimary : AppColors.textDisabled,
          ),
        ),
      ],
    );
  }
}
