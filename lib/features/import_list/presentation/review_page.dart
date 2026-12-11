import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
            const _DuplicateWarning(),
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
                : () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('O sorteio chega na próxima fase'),
                    ),
                  ),
            child: const Text('Configurar sorteio'),
          ),
        ),
      ),
    );
  }
}

class _DuplicateWarning extends StatelessWidget {
  const _DuplicateWarning();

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
            child: Text(
              'Tem nome repetido na lista. Confere se é a mesma pessoa.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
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
