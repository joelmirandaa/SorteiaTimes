import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/team_colors.dart';
import '../../../core/widgets/dashed_border.dart';
import '../../draw/application/draw_controller.dart';
import '../../draw/domain/draw_models.dart';
import '../../import_list/application/roster_controller.dart';
import '../application/team_colors_controller.dart';
import 'team_card.dart';
import 'team_color_sheet.dart';

/// Aba Times da pelada: times sorteados (docs/DESIGN.md, seção 7).
class TeamsTab extends ConsumerWidget {
  const TeamsTab({super.key});

  Future<void> _pickColor(
    BuildContext context,
    WidgetRef ref,
    DrawResult result,
    DrawnTeam team,
  ) async {
    final colors = ref.read(teamColorsProvider);
    final usedBy = <TeamColor, String>{
      for (final other in result.teams)
        if (other.index != team.index)
          colors[other.index]: teamName(colors[other.index]),
    };
    final picked = await showTeamColorSheet(
      context,
      current: colors[team.index],
      usedBy: usedBy,
    );
    if (picked == null) return;
    ref
        .read(teamColorsProvider.notifier)
        .setColor(team.index, picked, teamCount: result.teams.length);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(drawResultProvider);
    final colors = ref.watch(teamColorsProvider);
    final roster = ref.watch(rosterProvider);
    final starIds = {
      for (var i = 0; i < roster.length; i++)
        if (roster[i].isStar) i,
    };
    final text = Theme.of(context).textTheme;

    if (result == null) {
      return Center(
        child: Text('Nenhum sorteio ainda', style: text.labelMedium),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            children: [
              Text(_subtitle(result), style: text.labelMedium),
              const SizedBox(height: 12),
              // Times prontos não usam craque: os times já vieram montados.
              if (!result.readyTeams) ...[
                _StarHint(starCount: starIds.length),
                const SizedBox(height: 16),
              ],
              for (final team in result.teams) ...[
                TeamCard(
                  team: team,
                  color: colors[team.index],
                  starIds: starIds,
                  onToggleStar: (player) =>
                      ref.read(rosterProvider.notifier).toggleStar(player.id),
                  onPickColor: () => _pickColor(context, ref, result, team),
                ),
                const SizedBox(height: 12),
              ],
              if (result.rotation.isNotEmpty)
                _RotationCard(result: result, colors: colors),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => ref.read(drawResultProvider.notifier).draw(),
                icon: const Icon(Icons.shuffle_rounded),
                label: Text(
                  result.readyTeams
                      ? 'Sortear de novo quem começa'
                      : 'Sortear de novo',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _subtitle(DrawResult result) {
    final config = result.config;
    final parts = [
      if (result.readyTeams) 'Times prontos',
      '${result.totalPlayers} jogadores',
      '${config.teamCount} times de ${config.playersPerTeam}',
      if (result.rotation.isNotEmpty) '${result.rotation.length} no rodízio',
      if (result.teams.any((t) => t.isIncomplete)) '1 time incompleto',
    ];
    return parts.join(' · ');
  }
}

/// Explica a estrela de craque (docs/PROJETO.md, 3.3).
class _StarHint extends StatelessWidget {
  const _StarHint({required this.starCount});

  final int starCount;

  @override
  Widget build(BuildContext context) {
    final title = switch (starCount) {
      0 => 'Marque os craques na estrela',
      1 => '1 craque marcado',
      _ => '$starCount craques marcados',
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(color: AppColors.brandYellow, width: 4),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: AppColors.brandYellow),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Sorteie de novo e eles ficam em times diferentes. '
                  'Toque na faixa do time para trocar a cor.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Resumo do rodízio: quem entra em qual time.
class _RotationCard extends StatelessWidget {
  const _RotationCard({required this.result, required this.colors});

  final DrawResult result;
  final List<TeamColor> colors;

  @override
  Widget build(BuildContext context) {
    return DashedBorder(
      color: AppColors.brandOrange,
      radius: 16,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RODÍZIO · ${result.rotation.length}',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: AppColors.brandOrange),
            ),
            const SizedBox(height: 4),
            Text(
              result.readyTeams
                  ? 'Reservas de cada time, na ordem em que entram.'
                  : 'Quem sobrou reveza com estes times.',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            for (final team in result.teams)
              for (final (order, player) in team.reserves.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          player.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          result.readyTeams
                              ? '${order + 1}º no ${teamName(colors[team.index])}'
                              : 'entra no ${teamName(colors[team.index])}',
                          textAlign: TextAlign.end,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
