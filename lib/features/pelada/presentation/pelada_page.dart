import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../match/application/match_timer_controller.dart';
import '../../match/domain/match_timer.dart';
import '../../match/presentation/match_timer_tab.dart';
import '../application/pelada_controller.dart';
import '../../players/presentation/players_tab.dart';
import '../../report/presentation/export_actions.dart';
import '../../summary/presentation/finalize_flow.dart';
import '../../summary/presentation/summary_tab.dart';
import '../../teams/presentation/teams_tab.dart';

/// Tela da pelada com abas (docs/DESIGN.md, seção 6).
///
/// Abas: Times · Jogo · Jogadores · Resumo.
class PeladaPage extends StatelessWidget {
  const PeladaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Row(
            children: [
              Image.asset(
                'assets/branding/icon.png',
                height: 32,
                semanticLabel: 'SorteiaTime',
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Consumer(
                  builder: (context, ref, _) => Text(
                    ref.watch(peladaProvider.select((p) => p.name)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          actions: const [_TimerChip(), _PeladaMenu()],
          bottom: const TabBar(
            indicatorColor: AppColors.brandGreen,
            indicatorWeight: 3,
            labelColor: AppColors.brandGreen,
            unselectedLabelColor: AppColors.textSecondary,
            dividerColor: AppColors.border,
            labelStyle: TextStyle(
              fontFamily: AppTypography.body,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
            labelPadding: EdgeInsets.symmetric(horizontal: 4),
            tabs: [
              Tab(text: 'Times'),
              Tab(text: 'Jogo'),
              Tab(text: 'Jogadores'),
              Tab(text: 'Resumo'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [TeamsTab(), MatchTimerTab(), PlayersTab(), SummaryTab()],
        ),
      ),
    );
  }
}

/// Menu ⋮: finalizar e exportar sem precisar ir até o Resumo.
class _PeladaMenu extends ConsumerWidget {
  const _PeladaMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: 'Mais opções',
      color: AppColors.surfaceRaised,
      onSelected: (value) async {
        switch (value) {
          case 'finalize':
            final done = await finalizePelada(context, ref);
            if (done && context.mounted) {
              DefaultTabController.of(context).animateTo(3);
            }
          case 'pdf':
            await exportPdf(context, ref, ref.read(currentReportProvider));
          case 'sheet':
            await exportSpreadsheet(context, ref, [
              ref.read(currentReportProvider),
            ]);
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'finalize', child: Text('Finalizar pelada')),
        PopupMenuItem(value: 'pdf', child: Text('Exportar PDF')),
        PopupMenuItem(value: 'sheet', child: Text('Exportar planilha')),
      ],
    );
  }
}

/// Tempo restante sempre visível na barra superior; toque leva à aba Jogo.
class _TimerChip extends ConsumerStatefulWidget {
  const _TimerChip();

  @override
  ConsumerState<_TimerChip> createState() => _TimerChipState();
}

class _TimerChipState extends ConsumerState<_TimerChip> {
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    _refresh = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (ref.read(matchTimerProvider).status == TimerStatus.running) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(matchTimerProvider);
    if (timer.status == TimerStatus.idle) return const SizedBox.shrink();

    final finished = timer.status == TimerStatus.finished;
    final color = switch (timer.status) {
      TimerStatus.running => AppColors.brandLime,
      TimerStatus.finished => AppColors.danger,
      _ => AppColors.textSecondary,
    };

    return Semantics(
      button: true,
      label: finished
          ? 'Tempo acabou. Abrir cronômetro'
          : 'Cronômetro: ${formatClock(timer.remaining(clock.now()))}. '
                'Abrir cronômetro',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => DefaultTabController.of(context).animateTo(1),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.timer_outlined, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                finished ? 'FIM' : formatClock(timer.remaining(clock.now())),
                style: AppTypography.number.copyWith(
                  fontSize: 15,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
