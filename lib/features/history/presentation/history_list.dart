import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../report/domain/pelada_report.dart';
import '../../report/presentation/export_actions.dart';
import '../application/history_repository.dart';

/// "Peladas anteriores" na tela inicial.
class HistoryList extends ConsumerWidget {
  const HistoryList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    return history.when(
      loading: () => const _Skeleton(),
      error: (_, _) => const _Message(
        icon: Icons.error_outline_rounded,
        text: 'Não deu para abrir o histórico',
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return const _Message(
            icon: Icons.history_rounded,
            text:
                'Nenhuma pelada ainda. Elas aparecem aqui depois de '
                'finalizadas.',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final e in entries) HistoryTile(entry: e),
            if (entries.length > 1) ...[
              const SizedBox(height: 4),
              OutlinedButton.icon(
                onPressed: () => _exportAll(context, ref),
                icon: const Icon(Icons.table_chart_outlined),
                label: Text('Planilha com as ${entries.length} peladas'),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _exportAll(BuildContext context, WidgetRef ref) async {
    final reports = await ref.read(historyRepositoryProvider).getAll();
    if (!context.mounted || reports.isEmpty) return;
    await exportSpreadsheet(context, ref, reports);
  }
}

class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final d = entry.date;
    final details = [
      entry.playerCount == 1 ? '1 jogador' : '${entry.playerCount} jogadores',
      if (entry.teamCount > 0)
        entry.teamCount == 1 ? '1 time' : '${entry.teamCount} times',
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.historyDetail(entry.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 56,
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(12),
                  border: const Border(
                    left: BorderSide(color: AppColors.brandLime, width: 3),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      d.day.toString().padLeft(2, '0'),
                      style: const TextStyle(
                        fontFamily: AppTypography.display,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                        height: 1,
                        color: AppColors.brandLime,
                      ),
                    ),
                    Text(
                      _months[d.month - 1],
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${weekdayName(d)}, ${formatDate(d)}',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    Text(details, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _months = [
  'JAN',
  'FEV',
  'MAR',
  'ABR',
  'MAI',
  'JUN',
  'JUL',
  'AGO',
  'SET',
  'OUT',
  'NOV',
  'DEZ',
];

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textDisabled, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text, style: Theme.of(context).textTheme.labelMedium),
            ),
          ],
        ),
      ),
    );
  }
}

/// Blocos pulsando enquanto o histórico abre (DESIGN: skeleton só aqui).
class _Skeleton extends StatefulWidget {
  const _Skeleton();

  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.4, end: 1.0).animate(_pulse),
      child: Column(
        children: [
          for (var i = 0; i < 2; i++)
            Container(
              height: 80,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
        ],
      ),
    );
  }
}
