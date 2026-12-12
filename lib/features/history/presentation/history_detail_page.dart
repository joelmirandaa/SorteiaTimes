import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../report/domain/pelada_report.dart';
import '../../report/presentation/export_actions.dart';
import '../../summary/presentation/summary_tab.dart';
import '../application/history_repository.dart';

final _savedReportProvider = FutureProvider.autoDispose
    .family<PeladaReport?, String>(
      (ref, id) => ref.watch(historyRepositoryProvider).get(id),
    );

/// Pelada do histórico: destaques, classificação, exportar e excluir.
class HistoryDetailPage extends ConsumerWidget {
  const HistoryDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(_savedReportProvider(id));
    final report = saved.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(report?.name ?? 'Pelada', overflow: TextOverflow.ellipsis),
        actions: [
          if (report != null)
            IconButton(
              tooltip: 'Excluir do histórico',
              onPressed: () => _delete(context, ref, report),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: switch (saved) {
        AsyncData(value: final r?) => _Body(report: r),
        AsyncData() || AsyncError() => const Center(
          child: Text('Essa pelada não está mais no histórico'),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    PeladaReport report,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Excluir pelada?'),
        content: Text(
          '"${report.name}" de ${formatDate(report.date)} sai do histórico '
          'e não dá para desfazer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: AppColors.textPrimary,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await ref.read(historyRepositoryProvider).delete(report.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Pelada excluída')));
    context.pop();
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.report});

  final PeladaReport report;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final price = report.pricePerPerson;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(report.name.toUpperCase(), style: text.headlineMedium),
                const SizedBox(height: 2),
                Text(
                  '${weekdayName(report.date)}, ${formatDate(report.date)}',
                  style: text.labelMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    '${report.allPlayers.length} jogadores',
                    if (report.teams.isNotEmpty) '${report.teams.length} times',
                    if (price != null) '${formatMoney(price)} por pessoa',
                  ].join(' · '),
                  style: text.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExportButtons(report: report),
        const SizedBox(height: 20),
        Text('Destaques do dia', style: text.headlineMedium),
        const SizedBox(height: 8),
        HighlightsList(highlights: report.highlights),
        if (report.teams.length > 1) ...[
          const SizedBox(height: 20),
          Text('Classificação', style: text.headlineMedium),
          const SizedBox(height: 8),
          StandingsCard(report: report),
        ],
      ],
    );
  }
}
