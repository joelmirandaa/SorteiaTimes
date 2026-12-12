import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../application/roster_controller.dart';
import '../domain/list_parser.dart';

/// Revisar os nomes que o app entendeu (docs/DESIGN.md, seção 7).
class ReviewPage extends ConsumerWidget {
  const ReviewPage({super.key});

  Future<String?> _askName(
    BuildContext context, {
    required String title,
    String initial = '',
  }) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Nome do jogador'),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(rosterProvider);
    final roster = ref.read(rosterProvider.notifier);
    final text = Theme.of(context).textTheme;
    final hasDuplicates = players.any((p) => p.isDuplicate);
    final missing = missingNumbers(players);
    final allUnnumbered =
        players.isNotEmpty && players.every((p) => p.isUnnumbered);
    final someUnnumbered = !allUnnumbered && players.any((p) => p.isUnnumbered);

    return Scaffold(
      appBar: AppBar(title: const Text('Revisar lista')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          Text(
            '${players.length} '
            '${players.length == 1 ? 'jogador encontrado' : 'jogadores encontrados'}',
            style: text.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text('Toque no nome para corrigir.', style: text.labelMedium),
          if (hasDuplicates) ...[
            const SizedBox(height: 12),
            const _Warning(
              'Tem nome repetido na lista. Confere se é a mesma pessoa.',
            ),
          ],
          if (allUnnumbered) ...[
            const SizedBox(height: 12),
            const _Warning(
              'A lista não tinha números: cada linha virou um jogador. '
              'Remova o que não for nome.',
            ),
          ],
          if (someUnnumbered) ...[
            const SizedBox(height: 12),
            const _Warning(
              'Tem nome sem número na lista (marcado SEM NÚMERO). '
              'Confere se é mesmo um jogador.',
            ),
          ],
          if (missing.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Warning(missingMessage(missing)),
          ],
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < players.length; i++) ...[
                  if (i > 0) const Divider(indent: 16, endIndent: 16),
                  _PlayerRow(
                    player: players[i],
                    onEdit: () async {
                      final name = await _askName(
                        context,
                        title: 'Editar jogador',
                        initial: players[i].name,
                      );
                      if (name != null) roster.rename(i, name);
                    },
                    onRemove: () => roster.remove(i),
                  ),
                ],
                if (players.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Nenhum jogador na lista',
                      style: text.labelMedium,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () async {
              final name = await _askName(context, title: 'Adicionar jogador');
              if (name != null) roster.add(name);
            },
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('Adicionar jogador'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: players.isEmpty
                ? null
                : () => context.push(AppRoutes.drawSetup),
            child: const Text('Configurar sorteio'),
          ),
        ),
      ),
    );
  }
}

/// Números entre 1 e o maior da lista que não viraram jogador. Só avisa
/// quando tem menos jogadores que o maior número (lista começando no 0 ou
/// com número trocado por outro não tem ninguém faltando).
List<int> missingNumbers(List<ParsedPlayer> players) {
  if (players.isEmpty) return const [];
  final numbers = {for (final p in players) p.number};
  final last = numbers.reduce((a, b) => a > b ? a : b);
  if (players.length >= last) return const [];
  return [
    for (var n = 1; n <= last; n++)
      if (!numbers.contains(n)) n,
  ];
}

String missingMessage(List<int> missing) {
  final shown = missing.take(6).join(', ');
  final more = missing.length > 6 ? ' e mais ${missing.length - 6}' : '';
  return missing.length == 1
      ? 'O número $shown ficou sem nome. Se era vaga vazia, tudo certo. '
            'Se não, adicione o jogador.'
      : 'Os números $shown$more ficaram sem nome. Se eram vagas vazias, '
            'tudo certo. Se não, adicione os jogadores.';
}

class _Warning extends StatelessWidget {
  const _Warning(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(color: AppColors.brandOrange, width: 4),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.brandOrange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({
    required this.player,
    required this.onEdit,
    required this.onRemove,
  });

  final ParsedPlayer player;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 4),
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              SizedBox(
                width: 32,
                child: Text(
                  '${player.number}',
                  style: AppTypography.number.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  player.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (player.isUnnumbered && !player.isDuplicate)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'SEM NÚMERO',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandOrange,
                    ),
                  ),
                ),
              if (player.isDuplicate)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'REPETIDO',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandOrange,
                    ),
                  ),
                ),
              IconButton(
                tooltip: 'Remover ${player.name}',
                onPressed: onRemove,
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
