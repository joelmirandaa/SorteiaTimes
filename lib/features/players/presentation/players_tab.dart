import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/team_colors.dart';
import '../../draw/application/draw_controller.dart';
import '../../draw/domain/draw_models.dart';
import '../../import_list/application/roster_controller.dart';
import '../../import_list/domain/list_parser.dart';
import '../../teams/application/team_colors_controller.dart';
import '../application/player_stats_controller.dart';
import '../domain/player_stats.dart';
import 'player_actions.dart';
import 'player_row.dart';
import 'player_sheet.dart';

/// Aba Jogadores: marcar tudo sem sair da tela (docs/DESIGN.md, seção 7).
class PlayersTab extends ConsumerStatefulWidget {
  const PlayersTab({super.key});

  @override
  ConsumerState<PlayersTab> createState() => _PlayersTabState();
}

class _PlayersTabState extends ConsumerState<PlayersTab> {
  /// Modo Marcar faltas: a lista vira uma seleção.
  bool _selecting = false;

  @override
  Widget build(BuildContext context) {
    final roster = ref.watch(rosterProvider);
    final stats = ref.watch(playerStatsProvider);
    final sections = _sections(
      roster.length,
      ref.watch(drawResultProvider),
      ref.watch(teamColorsProvider),
    );
    final text = Theme.of(context).textTheme;

    if (roster.isEmpty) {
      return Center(
        child: Text('Nenhum jogador na lista', style: text.labelMedium),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(_summary(roster.length, stats), style: text.labelMedium),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _selecting ? const _SelectingHint() : const _TapHint(),
            ),
            const SizedBox(width: 12),
            _selecting
                ? FilledButton.icon(
                    onPressed: () => setState(() => _selecting = false),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Pronto'),
                  )
                : OutlinedButton.icon(
                    onPressed: () => setState(() => _selecting = true),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(
                        color: AppColors.danger,
                        width: 1.5,
                      ),
                    ),
                    icon: const Icon(Icons.person_off_outlined),
                    label: const Text('Marcar faltas'),
                  ),
          ],
        ),
        const SizedBox(height: 16),
        for (final section in sections) ...[
          _SectionCard(
            section: section,
            child: Column(
              children: [
                for (var i = 0; i < section.entries.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 12,
                      endIndent: 12,
                      color: AppColors.border,
                    ),
                  _row(section.entries[i], roster, stats),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _row(
    _Entry entry,
    List<ParsedPlayer> roster,
    Map<int, PlayerStats> stats,
  ) {
    final player = roster[entry.id];
    final actions = PlayerActions(
      context,
      ref,
      id: entry.id,
      name: player.name,
    );
    return PlayerRow(
      key: ValueKey('player-${entry.id}'),
      name: player.name,
      isStar: player.isStar,
      isReserve: entry.isReserve,
      stats: stats[entry.id] ?? PlayerStats.empty,
      selecting: _selecting,
      onTap: _selecting
          ? () => ref.read(playerStatsProvider.notifier).toggleAbsent(entry.id)
          : () => showPlayerSheet(context, id: entry.id),
      onLongPress: actions.toggleAbsent,
      onGoal: () => actions.goal(),
    );
  }

  String _summary(int total, Map<int, PlayerStats> stats) {
    final values = stats.values;
    final paid = values.where((s) => s.payment.isPaid).length;
    final absent = values.where((s) => s.isAbsent).length;
    return [
      '$total jogadores',
      paid == 1 ? '1 pagou' : '$paid pagaram',
      if (absent > 0) absent == 1 ? '1 faltou' : '$absent faltaram',
    ].join(' · ');
  }

  /// Um bloco por time (com o rodízio junto) e, no fim, quem ficou fora do
  /// sorteio. Sem sorteio, todo mundo num bloco só.
  List<_Section> _sections(
    int total,
    DrawResult? result,
    List<TeamColor> colors,
  ) {
    if (result == null) {
      return [
        _Section(
          title: 'Jogadores',
          entries: [for (var i = 0; i < total; i++) _Entry(i)],
        ),
      ];
    }
    final placed = <int>{};
    final sections = <_Section>[];
    for (final team in result.teams) {
      final color = colors[team.index];
      final entries = [
        for (final p in team.players) _Entry(p.id),
        for (final p in team.reserves) _Entry(p.id, isReserve: true),
      ].where((e) => e.id < total).toList();
      placed.addAll(entries.map((e) => e.id));
      sections.add(
        _Section(title: teamName(color), color: color, entries: entries),
      );
    }
    final outside = [
      for (var i = 0; i < total; i++)
        if (!placed.contains(i)) _Entry(i),
    ];
    if (outside.isNotEmpty) {
      sections.add(_Section(title: 'Fora do sorteio', entries: outside));
    }
    return sections;
  }
}

class _Entry {
  const _Entry(this.id, {this.isReserve = false});

  final int id;
  final bool isReserve;
}

class _Section {
  const _Section({required this.title, required this.entries, this.color});

  final String title;
  final TeamColor? color;
  final List<_Entry> entries;
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section, required this.child});

  final _Section section;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = section.color;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: color?.background ?? AppColors.textDisabled,
                  width: 6,
                ),
                bottom: const BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    section.title.toUpperCase(),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  '${section.entries.length}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _TapHint extends StatelessWidget {
  const _TapHint();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Toque no nome para abrir o painel, na bola para somar gol. '
      'Segure o nome para marcar falta.',
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}

class _SelectingHint extends StatelessWidget {
  const _SelectingHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(color: AppColors.danger, width: 4),
        ),
      ),
      child: Text(
        'Toque em quem faltou. Quem você não tocar continua como está.',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.textPrimary),
      ),
    );
  }
}
