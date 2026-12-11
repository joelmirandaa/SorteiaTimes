import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../import_list/application/roster_controller.dart';
import '../application/player_stats_controller.dart';
import '../domain/player_stats.dart';
import 'player_actions.dart';
import 'stat_badges.dart';

/// Painel rápido do jogador (PROJETO 3.6): botões grandes para tudo.
Future<void> showPlayerSheet(BuildContext context, {required int id}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PlayerSheet(id: id),
  );
}

class _PlayerSheet extends ConsumerWidget {
  const _PlayerSheet({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roster = ref.watch(rosterProvider);
    if (id >= roster.length) return const SizedBox.shrink();
    final player = roster[id];
    final stats = ref.watch(
      playerStatsProvider.select((all) => all[id] ?? PlayerStats.empty),
    );
    final actions = PlayerActions(context, ref, id: id, name: player.name)
      ..showSnackBar = false;
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    player.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.headlineSmall,
                  ),
                ),
                const SizedBox(width: 8),
                PresenceTag(stats.presence),
                IconButton(
                  tooltip: player.isStar
                      ? 'Desmarcar ${player.name} como craque'
                      : 'Marcar ${player.name} como craque',
                  isSelected: player.isStar,
                  onPressed: () =>
                      ref.read(rosterProvider.notifier).toggleStar(id),
                  iconSize: 32,
                  icon: const Icon(Icons.star_outline_rounded),
                  selectedIcon: const Icon(
                    Icons.star_rounded,
                    color: AppColors.brandYellow,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const _SectionLabel('Gols'),
            Row(
              children: [
                SizedBox.square(
                  dimension: 64,
                  child: OutlinedButton(
                    onPressed: stats.goals > 0 ? () => actions.goal(-1) : null,
                    style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                    child: const Icon(
                      Icons.remove_rounded,
                      size: 28,
                      semanticLabel: 'Tirar 1 gol',
                    ),
                  ),
                ),
                SizedBox(
                  width: 72,
                  child: Text(
                    '${stats.goals}',
                    textAlign: TextAlign.center,
                    semanticsLabel: goalsLabel(stats.goals),
                    style: AppTypography.number.copyWith(
                      fontSize: 32,
                      color: stats.goals > 0
                          ? AppColors.brandLime
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: SizedBox(
                    height: 64,
                    child: FilledButton.icon(
                      onPressed: () => actions.goal(),
                      icon: const Icon(Icons.sports_soccer_rounded, size: 28),
                      label: const Text('+1 gol'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const _SectionLabel('Cartões'),
            Row(
              children: [
                for (final type in CardType.values) ...[
                  if (type == CardType.red) const SizedBox(width: 12),
                  Expanded(
                    child: _CardButton(
                      type: type,
                      count: stats.cards(type),
                      onAdd: () => actions.card(type),
                      onRemove: () => actions.card(type, -1),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            const _SectionLabel('Pagamento'),
            _Options<Payment>(
              values: Payment.values,
              selected: stats.payment,
              label: (p) => p.label,
              color: paymentColor,
              onSelected: actions.payment,
            ),
            const SizedBox(height: 20),
            const _SectionLabel('Presença'),
            _Options<Presence>(
              values: Presence.values,
              selected: stats.mark,
              label: (p) => p.label,
              color: presenceColor,
              onSelected: actions.presence,
            ),
            if (stats.mark == Presence.unmarked && stats.hasActivity) ...[
              const SizedBox(height: 8),
              Text(
                'Já conta como presente: tem gol, cartão ou pagamento.',
                style: text.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Botão grande do cartão; "Tirar" aparece quando já tem algum.
class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.type,
    required this.count,
    required this.onAdd,
    required this.onRemove,
  });

  final CardType type;
  final int count;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final short = type == CardType.yellow ? 'Amarelo' : 'Vermelho';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 64,
          child: OutlinedButton(
            onPressed: onAdd,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              side: BorderSide(
                color: type == CardType.yellow
                    ? AppColors.cardYellow
                    : AppColors.cardRed,
                width: 1.5,
              ),
              foregroundColor: AppColors.textPrimary,
            ),
            child: Semantics(
              label: 'Dar ${type.label.toLowerCase()}. Tem $count',
              excludeSemantics: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CardIcon(type, size: 24),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('$short  $count'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(
          height: 40,
          child: count > 0
              ? TextButton(
                  onPressed: onRemove,
                  child: Text('Tirar 1 ${short.toLowerCase()}'),
                )
              : null,
        ),
      ],
    );
  }
}

/// Escolha única com botões grandes (pagamento e presença).
class _Options<T> extends StatelessWidget {
  const _Options({
    required this.values,
    required this.selected,
    required this.label,
    required this.color,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final Color Function(T) color;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < values.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _option(values[i])),
        ],
      ],
    );
  }

  Widget _option(T value) {
    final isSelected = value == selected;
    final tone = color(value);
    return Semantics(
      selected: isSelected,
      child: SizedBox(
        height: 64,
        child: OutlinedButton(
          onPressed: isSelected ? null : () => onSelected(value),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            backgroundColor: isSelected ? tone : null,
            disabledBackgroundColor: tone,
            disabledForegroundColor: AppColors.textPrimary,
            foregroundColor: AppColors.textPrimary,
            side: BorderSide(
              color: isSelected ? tone : AppColors.border,
              width: 1.5,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label(value), maxLines: 1),
          ),
        ),
      ),
    );
  }
}
