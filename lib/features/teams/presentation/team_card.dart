import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/theme/team_colors.dart';
import '../../draw/domain/draw_models.dart';
import '../application/team_colors_controller.dart';

/// Card de um time sorteado (docs/DESIGN.md, seção 7, aba Times).
///
/// Toque na faixa troca a cor do time; toque na estrela marca o craque.
class TeamCard extends StatelessWidget {
  const TeamCard({
    super.key,
    required this.team,
    required this.color,
    required this.starIds,
    required this.onToggleStar,
    required this.onPickColor,
  });

  final DrawnTeam team;
  final TeamColor color;

  /// Jogadores marcados como craque agora (podem mudar depois do sorteio).
  final Set<int> starIds;
  final ValueChanged<DrawPlayer> onToggleStar;
  final VoidCallback onPickColor;

  @override
  Widget build(BuildContext context) {
    final count = team.players.length;
    final name = teamName(color);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: color.background,
            child: InkWell(
              onTap: onPickColor,
              child: Semantics(
                button: true,
                label: 'Trocar cor do $name',
                excludeSemantics: true,
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: color.border == null
                        ? null
                        : Border(bottom: BorderSide(color: color.border!)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          name.toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTypography.display,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: color.foreground,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Etiqueta e contador encolhem antes do nome do time.
                      Flexible(
                        flex: 2,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Row(
                            children: [
                              if (team.isIncomplete) ...[
                                _Tag(
                                  label: 'INCOMPLETO',
                                  color: color.foreground,
                                ),
                                const SizedBox(width: 8),
                              ],
                              Text(
                                count == 1 ? '1 JOGADOR' : '$count JOGADORES',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: color.foreground,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.palette_outlined,
                                size: 20,
                                color: color.foreground,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          for (var i = 0; i < team.players.length; i++) ...[
            if (i > 0) const Divider(indent: 16, endIndent: 16),
            _PlayerLine(
              player: team.players[i],
              isStar: starIds.contains(team.players[i].id),
              onToggleStar: () => onToggleStar(team.players[i]),
            ),
          ],
          if (team.reserves.isNotEmpty) ...[
            const Divider(),
            for (final reserve in team.reserves)
              _PlayerLine(
                player: reserve,
                isStar: starIds.contains(reserve.id),
                onToggleStar: () => onToggleStar(reserve),
                isReserve: true,
              ),
          ],
        ],
      ),
    );
  }
}

class _PlayerLine extends StatelessWidget {
  const _PlayerLine({
    required this.player,
    required this.isStar,
    required this.onToggleStar,
    this.isReserve = false,
  });

  final DrawPlayer player;
  final bool isStar;
  final VoidCallback onToggleStar;
  final bool isReserve;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.only(left: 4, right: 16),
        child: Row(
          children: [
            IconButton(
              tooltip: isStar
                  ? 'Desmarcar ${player.name} como craque'
                  : 'Marcar ${player.name} como craque',
              onPressed: onToggleStar,
              isSelected: isStar,
              icon: const Icon(
                Icons.star_outline_rounded,
                color: AppColors.textDisabled,
              ),
              selectedIcon: const Icon(
                Icons.star_rounded,
                color: AppColors.brandYellow,
              ),
            ),
            Expanded(
              child: Text(
                player.name,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isReserve
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                ),
              ),
            ),
            if (isReserve)
              const _Tag(label: 'RODÍZIO', color: AppColors.brandOrange),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
