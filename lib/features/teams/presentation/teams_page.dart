import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/dashed_border.dart';
import '../../draw/application/draw_controller.dart';
import '../../draw/domain/draw_models.dart';
import 'team_card.dart';

/// Times sorteados (docs/DESIGN.md, seção 7, aba Times).
class TeamsPage extends ConsumerWidget {
  const TeamsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(drawResultProvider);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Times prontos')),
      body: result == null
          ? Center(child: Text('Nenhum sorteio ainda', style: text.labelMedium))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                Text(_subtitle(result), style: text.labelMedium),
                const SizedBox(height: 16),
                for (final team in result.teams) ...[
                  TeamCard(team: team, color: defaultTeamColor(team.index)),
                  const SizedBox(height: 12),
                ],
                if (result.rotation.isNotEmpty) _RotationCard(result: result),
              ],
            ),
      bottomNavigationBar: result == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: OutlinedButton.icon(
                  onPressed: () => ref.read(drawResultProvider.notifier).draw(),
                  icon: const Icon(Icons.shuffle_rounded),
                  label: const Text('Sortear de novo'),
                ),
              ),
            ),
    );
  }

  String _subtitle(DrawResult result) {
    final config = result.config;
    final parts = [
      '${result.totalPlayers} jogadores',
      '${config.teamCount} times de ${config.playersPerTeam}',
      if (result.rotation.isNotEmpty) '${result.rotation.length} no rodízio',
      if (result.teams.any((t) => t.isIncomplete)) '1 time incompleto',
    ];
    return parts.join(' · ');
  }
}

/// Resumo do rodízio: quem entra em qual time.
class _RotationCard extends StatelessWidget {
  const _RotationCard({required this.result});

  final DrawResult result;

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
              'Quem sobrou reveza com estes times.',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            for (final team in result.teams)
              for (final player in team.reserves)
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
                      Text(
                        'entra no ${team.name}',
                        style: Theme.of(context).textTheme.labelMedium,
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
