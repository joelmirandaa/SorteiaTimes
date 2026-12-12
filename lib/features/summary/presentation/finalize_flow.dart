import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../history/application/history_repository.dart';
import '../../import_list/application/roster_controller.dart';
import '../../pelada/application/pelada_controller.dart';
import '../../players/application/player_stats_controller.dart';

/// Finalizar a pelada (PROJETO 3.9): confirma quem está como Faltou, marca a
/// pelada como finalizada e salva no histórico. Devolve `false` se o usuário
/// desistiu.
Future<bool> finalizePelada(BuildContext context, WidgetRef ref) async {
  final roster = ref.read(rosterProvider);
  final absent = ref.read(absentIdsProvider);
  final names = [
    for (var i = 0; i < roster.length; i++)
      if (absent.contains(i)) roster[i].name,
  ];

  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('Finalizar a pelada?'),
      content: Text(
        names.isEmpty
            ? 'Ninguém está como Faltou. Se alguém não foi, marque na aba '
                  'Jogadores antes de finalizar.'
            : '${names.length == 1 ? '1 falta' : '${names.length} faltas'}: '
                  '${names.join(', ')}.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Voltar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Finalizar'),
        ),
      ],
    ),
  );
  if (ok != true) return false;

  ref.read(peladaProvider.notifier).finalize();
  await ref
      .read(historyRepositoryProvider)
      .save(ref.read(currentReportProvider));
  return true;
}
