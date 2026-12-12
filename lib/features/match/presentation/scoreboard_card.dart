import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/theme/team_colors.dart';
import '../../draw/application/draw_controller.dart';
import '../../draw/domain/draw_models.dart';
import '../../import_list/application/roster_controller.dart';
import '../../players/application/player_stats_controller.dart';
import '../../players/domain/player_stats.dart';
import '../../players/presentation/player_actions.dart';
import '../../teams/application/team_colors_controller.dart';
import '../application/match_controller.dart';
import '../application/match_timer_controller.dart';
import '../domain/match_models.dart';

/// Placar da partida na aba Jogo (PROJETO 3.7; DESIGN seção 7).
class ScoreboardCard extends ConsumerWidget {
  const ScoreboardCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(drawResultProvider);
    if (result == null || result.teams.length < 2) {
      return const SizedBox.shrink();
    }
    final session = ref.watch(matchProvider);
    final colors = ref.watch(teamColorsProvider);
    final current = session.current;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (current == null)
          _NewMatch(teamCount: result.teams.length, colors: colors)
        else
          _LiveMatch(match: current, result: result, colors: colors),
        if (session.finished.isNotEmpty) ...[
          const SizedBox(height: 12),
          _FinishedMatches(matches: session.finished, colors: colors),
        ],
      ],
    );
  }
}

/// Escolher Time A × Time B e começar.
class _NewMatch extends ConsumerStatefulWidget {
  const _NewMatch({required this.teamCount, required this.colors});

  final int teamCount;
  final List<TeamColor> colors;

  @override
  ConsumerState<_NewMatch> createState() => _NewMatchState();
}

class _NewMatchState extends ConsumerState<_NewMatch> {
  int _a = 0;
  int _b = 1;

  @override
  Widget build(BuildContext context) {
    final count = widget.teamCount;
    if (_a >= count) _a = 0;
    if (_b >= count || _b == _a) _b = _a == 0 ? 1 : 0;
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Escolha os times', style: text.titleMedium),
            const SizedBox(height: 4),
            Text('Escolha a cor de cada time.', style: text.bodySmall),
            const SizedBox(height: 12),
            _TeamPicker(
              label: 'Time A',
              count: count,
              colors: widget.colors,
              selected: _a,
              // Escolher o time do outro lado troca os dois de lugar.
              onSelected: (i) => setState(() {
                if (i == _b) _b = _a;
                _a = i;
              }),
            ),
            const SizedBox(height: 8),
            _TeamPicker(
              label: 'Time B',
              count: count,
              colors: widget.colors,
              selected: _b,
              onSelected: (i) => setState(() {
                if (i == _a) _a = _b;
                _b = i;
              }),
            ),
            const SizedBox(height: 16),
            Text(
              '${teamName(widget.colors[_a])} × ${teamName(widget.colors[_b])}',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleMedium,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                onPressed: () => ref.read(matchProvider.notifier).start(_a, _b),
                icon: const Icon(Icons.sports_soccer_rounded),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Toque aqui para marcar os gols'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamPicker extends StatelessWidget {
  const _TeamPicker({
    required this.label,
    required this.count,
    required this.colors,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final int count;
  final List<TeamColor> colors;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 56,
          child: Text(label, style: Theme.of(context).textTheme.labelMedium),
        ),
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < count; i++)
                _TeamDot(
                  color: colors[i],
                  selected: i == selected,
                  onTap: () => onSelected(i),
                  semanticsLabel: '$label: ${teamName(colors[i])}',
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bolinha na cor do time (seleção de time).
class _TeamDot extends StatelessWidget {
  const _TeamDot({
    required this.color,
    required this.selected,
    required this.onTap,
    required this.semanticsLabel,
  });

  final TeamColor color;
  final bool selected;
  final VoidCallback onTap;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.background,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? AppColors.brandGreen
                  : (color.border ?? AppColors.border),
              width: selected ? 3 : 1,
            ),
          ),
          child: selected
              ? Icon(Icons.check_rounded, color: color.foreground)
              : null,
        ),
      ),
    );
  }
}

/// Placar ao vivo: Time A  2 × 1  Time B.
class _LiveMatch extends ConsumerWidget {
  const _LiveMatch({
    required this.match,
    required this.result,
    required this.colors,
  });

  final MatchRecord match;
  final DrawResult result;
  final List<TeamColor> colors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(matchProvider.notifier);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _side(context, ref, match.teamA)),
                Center(
                  child: Text(
                    '×',
                    style: AppTypography.number.copyWith(
                      fontSize: 28,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(child: _side(context, ref, match.teamB)),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => _pickCard(context, ref),
                icon: const _CardsIcon(),
                label: const Text('Dar cartão'),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                TextButton(
                  onPressed: () => _confirmCancel(context, controller),
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      controller.finish();
                      // Acabou a partida: o cronômetro para junto.
                      ref.read(matchTimerProvider.notifier).pause();
                    },
                    icon: const Icon(Icons.flag_rounded),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Encerrar partida'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _side(BuildContext context, WidgetRef ref, int team) {
    final color = colors[team];
    final goals = match.goalsOf(team);
    final name = teamName(color);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: color.background,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Text(
            name.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.display,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color.foreground,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$goals',
          textAlign: TextAlign.center,
          semanticsLabel: '$name: $goals',
          style: AppTypography.timer.copyWith(fontSize: 64, height: 1.1),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 48,
                child: IconButton.outlined(
                  tooltip: 'Tirar gol do $name',
                  onPressed: goals > 0 ? () => _removeGoal(ref, team) : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: () => _pickScorer(context, ref, team),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    child: Semantics(
                      label: 'Gol do $name',
                      excludeSemantics: true,
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('+ Gol'),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _removeGoal(WidgetRef ref, int team) {
    final goal = ref.read(matchProvider.notifier).removeTeamGoal(team);
    final scorer = goal?.playerId;
    if (scorer != null) {
      ref.read(playerStatsProvider.notifier).addGoal(scorer, -1);
    }
    HapticFeedback.lightImpact();
  }

  Future<void> _pickScorer(
    BuildContext context,
    WidgetRef ref,
    int team,
  ) async {
    final drawn = result.teams[team];
    final roster = ref.read(rosterProvider);
    final absent = ref.read(absentIdsProvider);
    final players = [
      ...drawn.players,
      ...drawn.reserves,
    ].where((p) => p.id < roster.length && !absent.contains(p.id)).toList();
    final name = teamName(colors[team]);

    // -1 = gol sem autor.
    final picked = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: Text(
                  'Quem fez o gol do $name?',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final p in players)
                ListTile(
                  minTileHeight: 52,
                  leading: Icon(
                    p.isStar ? Icons.star_rounded : Icons.person_outline,
                    color: p.isStar
                        ? AppColors.brandYellow
                        : AppColors.textSecondary,
                  ),
                  title: Text(roster[p.id].name),
                  onTap: () => Navigator.pop(context, p.id),
                ),
              ListTile(
                minTileHeight: 52,
                leading: const Icon(
                  Icons.sports_soccer_rounded,
                  color: AppColors.textSecondary,
                ),
                title: const Text('Gol sem autor'),
                subtitle: const Text('Conta só no placar'),
                onTap: () => Navigator.pop(context, -1),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    if (picked < 0) {
      ref.read(matchProvider.notifier).addTeamGoal(team);
      HapticFeedback.lightImpact();
      return;
    }
    await PlayerActions(
      context,
      ref,
      id: picked,
      name: roster[picked].name,
    ).goal();
  }

  Future<void> _pickCard(BuildContext context, WidgetRef ref) async {
    final roster = ref.read(rosterProvider);
    final absent = ref.read(absentIdsProvider);
    List<int> playersOf(int team) => [
      for (final p in [
        ...result.teams[team].players,
        ...result.teams[team].reserves,
      ])
        if (p.id < roster.length && !absent.contains(p.id)) p.id,
    ];

    final picked = await showModalBottomSheet<(int, CardType)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _CardSheet(
        teams: [match.teamA, match.teamB],
        colors: colors,
        playersOf: playersOf,
        names: [for (final p in roster) p.name],
      ),
    );
    if (picked == null || !context.mounted) return;
    await PlayerActions(
      context,
      ref,
      id: picked.$1,
      name: roster[picked.$1].name,
    ).card(picked.$2);
  }

  Future<void> _confirmCancel(
    BuildContext context,
    MatchController controller,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Cancelar a partida?'),
        content: const Text('O placar some. Os gols continuam nos jogadores.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancelar partida'),
          ),
        ],
      ),
    );
    if (ok == true) controller.cancel();
  }
}

/// Dois cartõezinhos (amarelo e vermelho) para o botão de cartão.
class _CardsIcon extends StatelessWidget {
  const _CardsIcon();

  @override
  Widget build(BuildContext context) {
    Widget card(Color color) => Container(
      width: 10,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        card(AppColors.cardYellow),
        const SizedBox(width: 3),
        card(AppColors.cardRed),
      ],
    );
  }
}

/// Cartão sem sair do cronômetro: escolhe o time da partida, o jogador e a
/// cor do cartão. Devolve (id do jogador, tipo do cartão).
class _CardSheet extends StatefulWidget {
  const _CardSheet({
    required this.teams,
    required this.colors,
    required this.playersOf,
    required this.names,
  });

  final List<int> teams;
  final List<TeamColor> colors;
  final List<int> Function(int team) playersOf;
  final List<String> names;

  @override
  State<_CardSheet> createState() => _CardSheetState();
}

class _CardSheetState extends State<_CardSheet> {
  late int _team = widget.teams.first;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final players = widget.playersOf(_team);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text('Cartão para quem?', style: text.titleMedium),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final team in widget.teams) ...[
                    if (team != widget.teams.first) const SizedBox(width: 8),
                    Expanded(child: _teamButton(team)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                children: [
                  for (final id in players)
                    ListTile(
                      minTileHeight: 56,
                      title: Text(
                        widget.names[id],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _cardButton(id, CardType.yellow),
                          const SizedBox(width: 8),
                          _cardButton(id, CardType.red),
                        ],
                      ),
                    ),
                  if (players.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Ninguém presente neste time.',
                        style: text.bodyMedium,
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

  Widget _teamButton(int team) {
    final color = widget.colors[team];
    final selected = team == _team;
    return Semantics(
      button: true,
      selected: selected,
      label: teamName(color),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => setState(() => _team = team),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppColors.brandGreen
                  : (color.border ?? AppColors.border),
              width: selected ? 3 : 1,
            ),
          ),
          child: Text(
            color.label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.display,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color.foreground,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cardButton(int id, CardType type) {
    final yellow = type == CardType.yellow;
    return Semantics(
      button: true,
      label: '${type.label} para ${widget.names[id]}',
      excludeSemantics: true,
      child: InkResponse(
        onTap: () => Navigator.pop(context, (id, type)),
        radius: 28,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Container(
              width: 22,
              height: 30,
              decoration: BoxDecoration(
                color: yellow ? AppColors.cardYellow : AppColors.cardRed,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Partidas já encerradas, da mais recente para a mais antiga.
class _FinishedMatches extends ConsumerWidget {
  const _FinishedMatches({required this.matches, required this.colors});

  final List<MatchRecord> matches;
  final List<TeamColor> colors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              matches.length == 1
                  ? '1 partida encerrada'
                  : '${matches.length} partidas encerradas',
              style: text.labelMedium,
            ),
            const SizedBox(height: 4),
            for (var i = matches.length - 1; i >= 0; i--)
              MatchResultRow(
                match: matches[i],
                colors: colors,
                number: i + 1,
                onDelete: () => _confirmDelete(context, ref, i),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    int index,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Apagar a partida ${index + 1}?'),
        content: const Text(
          'Sai da classificação. Os gols continuam nos jogadores.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
    if (ok == true) ref.read(matchProvider.notifier).removeFinished(index);
  }
}

/// "1  ● Vermelho 2 × 1 Amarelo ●".
class MatchResultRow extends StatelessWidget {
  const MatchResultRow({
    super.key,
    required this.match,
    required this.colors,
    required this.number,
    this.onDelete,
  });

  final MatchRecord match;
  final List<TeamColor> colors;
  final int number;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final a = colors[match.teamA];
    final b = colors[match.teamB];
    final winner = match.winner;
    TextStyle style(int team) => TextStyle(
      fontWeight: FontWeight.w700,
      color: winner == null || winner == team
          ? AppColors.textPrimary
          : AppColors.textSecondary,
    );

    return SizedBox(
      height: 44,
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$number',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          _dot(a),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              a.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style(match.teamA),
            ),
          ),
          Text(
            '${match.goalsA} × ${match.goalsB}',
            style: AppTypography.number.copyWith(fontSize: 18),
          ),
          Expanded(
            child: Text(
              b.label,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style(match.teamB),
            ),
          ),
          const SizedBox(width: 6),
          _dot(b),
          if (onDelete != null)
            IconButton(
              tooltip: 'Apagar partida $number',
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _dot(TeamColor color) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      color: color.background,
      shape: BoxShape.circle,
      border: color.border == null ? null : Border.all(color: color.border!),
    ),
  );
}
