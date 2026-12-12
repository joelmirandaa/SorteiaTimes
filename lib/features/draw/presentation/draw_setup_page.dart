import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/theme/team_colors.dart';
import '../../teams/application/team_colors_controller.dart';
import '../application/draw_controller.dart';
import '../domain/draw_models.dart';

/// Configurar o sorteio (docs/DESIGN.md, seção 7; docs/PROJETO.md, 3.2).
class DrawSetupPage extends ConsumerWidget {
  const DrawSetupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(drawConfigProvider);
    final summary = ref.watch(drawSummaryProvider);
    final controller = ref.read(drawConfigProvider.notifier);
    final mode = ref.watch(drawModeProvider);
    final ready = mode == DrawMode.prontos;
    final canDraw = ready ? ref.watch(canDrawReadyProvider) : summary.canDraw;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Configurar sorteio')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          Text('Bora sortear?', style: text.headlineMedium),
          const SizedBox(height: 4),
          Text(
            '${summary.totalPlayers} jogadores na lista',
            style: text.labelMedium,
          ),
          const SizedBox(height: 16),
          _ModeSwitch(
            mode: mode,
            onChanged: ref.read(drawModeProvider.notifier).set,
          ),
          const SizedBox(height: 16),
          if (ready)
            const _ReadyTeamsSection()
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    _CounterRow(
                      label: 'Quantidade de times',
                      value: config.teamCount,
                      min: DrawConfig.minTeams,
                      max: DrawConfig.maxTeams,
                      onChanged: controller.setTeamCount,
                    ),
                    const Divider(indent: 16, endIndent: 16),
                    _CounterRow(
                      label: 'Jogadores por time',
                      value: config.playersPerTeam,
                      min: DrawConfig.minPlayersPerTeam,
                      max: DrawConfig.maxPlayersPerTeam,
                      onChanged: controller.setPlayersPerTeam,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            _SummaryCard(summary: summary),
            if (summary.missing > 0) ...[
              const SizedBox(height: 12),
              _MissingWarning(
                summary: summary,
                onUseSuggestion: summary.suggestion == null
                    ? null
                    : () => controller.apply(summary.suggestion!),
              ),
            ],
            if (summary.leftover > 0) ...[
              const SizedBox(height: 24),
              Text('O que fazer com quem sobra?', style: text.titleMedium),
              const SizedBox(height: 12),
              _ModeOption(
                title: 'Time incompleto',
                description:
                    'Quem sobra forma mais um time, mesmo com menos jogadores.',
                icon: Icons.group_add_rounded,
                selected: config.leftoverMode == LeftoverMode.timeIncompleto,
                onTap: () =>
                    controller.setLeftoverMode(LeftoverMode.timeIncompleto),
              ),
              const SizedBox(height: 12),
              _ModeOption(
                title: 'Rodízio',
                description:
                    'Quem sobra reveza com os times. O app mostra quem entra '
                    'em qual time.',
                icon: Icons.sync_rounded,
                selected: config.leftoverMode == LeftoverMode.rodizio,
                onTap: () => controller.setLeftoverMode(LeftoverMode.rodizio),
              ),
            ],
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: canDraw
                ? () {
                    if (ref.read(drawResultProvider.notifier).draw()) {
                      context.push(AppRoutes.pelada);
                    }
                  }
                : null,
            icon: const Icon(Icons.shuffle_rounded),
            label: Text(ready ? 'Sortear quem começa' : 'Sortear'),
          ),
        ),
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
          _RoundButton(
            icon: Icons.remove_rounded,
            tooltip: 'Diminuir $label',
            onPressed: value > min ? () => onChanged(value - 1) : null,
          ),
          SizedBox(
            width: 48,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              semanticsLabel: '$label: $value',
              style: AppTypography.number.copyWith(
                fontSize: 22,
                color: AppColors.brandLime,
              ),
            ),
          ),
          _RoundButton(
            icon: Icons.add_rounded,
            tooltip: 'Aumentar $label',
            onPressed: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        backgroundColor: AppColors.surfaceRaised,
        foregroundColor: AppColors.brandGreen,
        disabledBackgroundColor: AppColors.surfaceRaised,
        disabledForegroundColor: AppColors.textDisabled,
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final DrawSummary summary;

  @override
  Widget build(BuildContext context) {
    final config = summary.config;
    final leftover = summary.leftover;
    final String? status;
    if (leftover > 0) {
      status = leftover == 1 ? 'Sobra 1 jogador' : 'Sobram $leftover jogadores';
    } else if (summary.missing == 0) {
      status = 'Times completos';
    } else {
      status = null;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: const Border(
          left: BorderSide(color: AppColors.brandGreen, width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${summary.totalPlayers} jogadores · '
            '${config.teamCount} times de ${config.playersPerTeam}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (status != null) ...[
            const SizedBox(height: 4),
            Text(
              status,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: leftover > 0
                    ? AppColors.brandOrange
                    : AppColors.brandLime,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MissingWarning extends StatelessWidget {
  const _MissingWarning({required this.summary, this.onUseSuggestion});

  final DrawSummary summary;
  final VoidCallback? onUseSuggestion;

  @override
  Widget build(BuildContext context) {
    final suggestion = summary.suggestion;
    final missing = summary.missing;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: const Border(
          left: BorderSide(color: AppColors.danger, width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            missing == 1
                ? 'Falta 1 jogador para completar os times'
                : 'Faltam $missing jogadores para completar os times',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (suggestion != null) ...[
            const SizedBox(height: 4),
            Text(
              'Sugestão: ${suggestion.teamCount} times de '
              '${suggestion.playersPerTeam}',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: onUseSuggestion,
              child: const Text('Usar sugestão'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.title,
    required this.description,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.surfaceRaised : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? AppColors.brandGreen : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 32,
                  color: selected
                      ? AppColors.brandGreen
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected
                      ? AppColors.brandGreen
                      : AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sortear times (principal) ou Times prontos (secundário).
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.onChanged});

  final DrawMode mode;
  final ValueChanged<DrawMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<DrawMode>(
      segments: const [
        ButtonSegment(
          value: DrawMode.sortear,
          icon: Icon(Icons.shuffle_rounded),
          label: Text('Sortear times'),
        ),
        ButtonSegment(
          value: DrawMode.prontos,
          icon: Icon(Icons.groups_rounded),
          label: Text('Times prontos'),
        ),
      ],
      selected: {mode},
      showSelectedIcon: false,
      onSelectionChanged: (selected) => onChanged(selected.first),
      style: SegmentedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textSecondary,
        selectedBackgroundColor: AppColors.brandGreen,
        selectedForegroundColor: AppColors.onBrandGreen,
        side: const BorderSide(color: AppColors.border),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Times prontos: confere os times da lista, quantos jogam por time e o app
/// sorteia quem começa (o resto entra depois, na ordem sorteada).
class _ReadyTeamsSection extends ConsumerWidget {
  const _ReadyTeamsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = ref.watch(readyTeamsProvider);
    final teams = ref.watch(readyTeamPlayersProvider);
    final perTeam = ref.watch(drawConfigProvider).playersPerTeam;
    final groups = ref.watch(listGroupCountProvider);
    final colors = ref.watch(teamColorsProvider);
    final readyController = ref.read(readyTeamsProvider.notifier);
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          groups >= DrawConfig.minTeams
              ? 'A lista veio com $groups times. O app sorteia quem começa '
                    'jogando em cada um; quem sobra entra depois.'
              : 'Monte os times: toque num jogador para passar para o outro '
                    'time. O app sorteia quem começa jogando em cada um.',
          style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                _CounterRow(
                  label: 'Quantidade de times',
                  value: ready.teamCount,
                  min: DrawConfig.minTeams,
                  max: DrawConfig.maxTeams,
                  onChanged: readyController.setTeamCount,
                ),
                const Divider(indent: 16, endIndent: 16),
                _CounterRow(
                  label: 'Jogadores por time',
                  value: perTeam,
                  min: DrawConfig.minPlayersPerTeam,
                  max: DrawConfig.maxPlayersPerTeam,
                  onChanged: ref
                      .read(drawConfigProvider.notifier)
                      .setPlayersPerTeam,
                ),
              ],
            ),
          ),
        ),
        for (var i = 0; i < teams.length; i++) ...[
          const SizedBox(height: 12),
          _ReadyTeamCard(
            color: colors[i],
            next: colors[(i + 1) % teams.length],
            players: teams[i],
            perTeam: perTeam,
            onMove: readyController.move,
          ),
        ],
      ],
    );
  }
}

class _ReadyTeamCard extends StatelessWidget {
  const _ReadyTeamCard({
    required this.color,
    required this.next,
    required this.players,
    required this.perTeam,
    required this.onMove,
  });

  final TeamColor color;
  final TeamColor next;
  final List<DrawPlayer> players;
  final int perTeam;
  final ValueChanged<int> onMove;

  String get _status {
    final count = players.length;
    if (count == 0) return 'Sem jogadores';
    final total = count == 1 ? '1 jogador' : '$count jogadores';
    if (count <= perTeam) return '$total · todos começam';
    final bench = count - perTeam;
    return '$total · $perTeam começam, '
        '${bench == 1 ? '1 entra' : '$bench entram'} depois';
  }

  @override
  Widget build(BuildContext context) {
    final name = teamName(color);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: color.background,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.toUpperCase(),
                  style: TextStyle(
                    fontFamily: AppTypography.display,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color.foreground,
                  ),
                ),
                Text(
                  _status,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color.foreground,
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < players.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            InkWell(
              onTap: () => onMove(players[i].id),
              child: Padding(
                padding: const EdgeInsets.only(left: 16, right: 4),
                child: SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          players[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip:
                            'Passar ${players[i].name} para o ${teamName(next)}',
                        onPressed: () => onMove(players[i].id),
                        icon: const Icon(
                          Icons.swap_horiz_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (players.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Toque num jogador de outro time para trazer para cá.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
