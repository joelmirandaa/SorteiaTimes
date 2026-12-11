import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/theme/team_colors.dart';
import '../../draw/domain/draw_models.dart';

/// Cor padrão de cada time, na ordem. A escolha da cor chega na fase 3.
TeamColor defaultTeamColor(int index) =>
    TeamColor.values[index % TeamColor.values.length];

/// Card de um time sorteado (docs/DESIGN.md, seção 7, aba Times).
class TeamCard extends StatelessWidget {
  const TeamCard({super.key, required this.team, required this.color});

  final DrawnTeam team;
  final TeamColor color;

  @override
  Widget build(BuildContext context) {
    final count = team.players.length;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: color.background,
              border: color.border == null
                  ? null
                  : Border(bottom: BorderSide(color: color.border!)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    team.name.toUpperCase(),
                    style: TextStyle(
                      fontFamily: AppTypography.display,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: color.foreground,
                    ),
                  ),
                ),
                if (team.isIncomplete) ...[
                  _Tag(label: 'INCOMPLETO', color: color.foreground),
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
              ],
            ),
          ),
          for (var i = 0; i < team.players.length; i++) ...[
            if (i > 0) const Divider(indent: 16, endIndent: 16),
            _PlayerLine(player: team.players[i]),
          ],
          if (team.reserves.isNotEmpty) ...[
            const Divider(),
            for (final reserve in team.reserves)
              _PlayerLine(player: reserve, isReserve: true),
          ],
        ],
      ),
    );
  }
}

class _PlayerLine extends StatelessWidget {
  const _PlayerLine({required this.player, this.isReserve = false});

  final DrawPlayer player;
  final bool isReserve;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            if (player.isStar) ...[
              const Icon(
                Icons.star_rounded,
                size: 20,
                color: AppColors.brandYellow,
                semanticLabel: 'Craque',
              ),
              const SizedBox(width: 6),
            ],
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
