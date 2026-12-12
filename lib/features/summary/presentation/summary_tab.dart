import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../app/theme/team_colors.dart';
import '../../match/presentation/scoreboard_card.dart';
import '../../match/domain/match_models.dart';
import '../../pelada/application/pelada_controller.dart';
import '../../report/domain/pelada_report.dart';
import '../../report/presentation/export_actions.dart';
import 'finalize_flow.dart';

/// Aba Resumo: destaques, classificação, finalizar e exportar
/// (docs/DESIGN.md, seção 7).
class SummaryTab extends ConsumerWidget {
  const SummaryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(peladaProvider);
    final report = ref.watch(currentReportProvider);
    final highlights = report.highlights;
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _PeladaCard(info: info),
        const SizedBox(height: 12),
        if (info.finalized) ...[
          const _FinalizedBanner(),
          const SizedBox(height: 20),
        ],
        Text('Destaques do dia', style: text.headlineMedium),
        const SizedBox(height: 8),
        HighlightsList(highlights: highlights),
        if (report.teams.length > 1) ...[
          const SizedBox(height: 20),
          Text('Classificação', style: text.headlineMedium),
          const SizedBox(height: 8),
          StandingsCard(report: report),
        ],
        const SizedBox(height: 24),
        SizedBox(
          height: 56,
          child: FilledButton.icon(
            onPressed: () => _finalize(context, ref),
            icon: const Icon(Icons.task_alt_rounded),
            label: Text(
              info.finalized ? 'Finalizar de novo' : 'Finalizar pelada',
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          info.finalized
              ? 'Mudou alguma coisa? Finalize de novo para atualizar o histórico.'
              : 'Ao finalizar você confere as faltas e a pelada vai para o histórico.',
          textAlign: TextAlign.center,
          style: text.bodySmall,
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 56,
          child: OutlinedButton.icon(
            onPressed: () => exportPdf(context, ref, report),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Exportar PDF'),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => exportSpreadsheet(context, ref, [report]),
          icon: const Icon(Icons.table_chart_outlined),
          label: const Text('Exportar planilha'),
        ),
      ],
    );
  }

  Future<void> _finalize(BuildContext context, WidgetRef ref) async {
    final done = await finalizePelada(context, ref);
    if (!done || !context.mounted) return;
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Pelada finalizada! Agora é só exportar.'),
        ),
      );
  }
}

class _PeladaCard extends ConsumerWidget {
  const _PeladaCard({required this.info});

  final PeladaInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final price = info.pricePerPerson;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    info.name.toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.headlineMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Mudar o nome da pelada',
                  onPressed: () => _editName(context, ref),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
            Text(
              '${weekdayName(info.date)}, ${formatDate(info.date)}',
              style: text.labelMedium,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    price == null
                        ? 'Sem valor por pessoa'
                        : 'Valor por pessoa: ${formatMoney(price)}',
                    style: text.bodyMedium,
                  ),
                ),
                TextButton(
                  onPressed: () => _editPrice(context, ref),
                  child: Text(price == null ? 'Definir' : 'Mudar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editName(BuildContext context, WidgetRef ref) async {
    final value = await _askText(
      context,
      title: 'Nome da pelada',
      initial: info.name,
      hint: 'Ex.: Pelada de sexta',
      capitalization: TextCapitalization.words,
    );
    if (value != null) ref.read(peladaProvider.notifier).rename(value);
  }

  Future<void> _editPrice(BuildContext context, WidgetRef ref) async {
    final current = info.pricePerPerson;
    final value = await _askText(
      context,
      title: 'Valor por pessoa (R\$)',
      initial: current == null
          ? ''
          : current.toStringAsFixed(2).replaceAll('.', ','),
      hint: 'Ex.: 10,00. Vazio = sem valor',
      keyboard: const TextInputType.numberWithOptions(decimal: true),
    );
    if (value == null) return;
    final parsed = double.tryParse(
      value
          .replaceAll('R\$', '')
          .replaceAll('.', '')
          .replaceAll(',', '.')
          .trim(),
    );
    ref.read(peladaProvider.notifier).setPrice(parsed);
  }
}

Future<String?> _askText(
  BuildContext context, {
  required String title,
  required String initial,
  required String hint,
  TextInputType? keyboard,
  TextCapitalization capitalization = TextCapitalization.none,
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
        keyboardType: keyboard,
        textCapitalization: capitalization,
        decoration: InputDecoration(hintText: hint),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, controller.text),
          child: const Text('Salvar'),
        ),
      ],
    ),
  );
}

class _FinalizedBanner extends StatelessWidget {
  const _FinalizedBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(color: AppColors.success, width: 4),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.success),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pelada finalizada e salva no histórico.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Os 5 destaques (time vencedor, artilheiro, mais cartões, pagamentos e
/// faltas). Usado também no histórico.
class HighlightsList extends StatelessWidget {
  const HighlightsList({super.key, required this.highlights});

  final ReportHighlights highlights;

  @override
  Widget build(BuildContext context) {
    final h = highlights;
    final team = h.bestTeam;

    String names(List<ReportPlayer> players) {
      final list = players.map((p) => p.name).toList();
      if (list.length <= 2) return list.join(' e ');
      return '${list.take(2).join(', ')} e mais ${list.length - 2}';
    }

    final cards = h.mostCards;
    final paymentDetail = [
      '${h.pix} Pix · ${h.cash} dinheiro',
      h.pending.isEmpty
          ? 'ninguém pendente'
          : (h.pending.length == 1
                ? '1 pendente'
                : '${h.pending.length} pendentes'),
      if (h.totalPix != null)
        '${formatMoney(h.totalPix!)} no Pix · '
            '${formatMoney(h.totalCash!)} em dinheiro',
    ].join('\n');

    return Column(
      children: [
        HighlightTile(
          label: 'Time vencedor',
          value: team == null ? 'Ainda não tem' : team.name,
          detail: team == null
              ? 'Encerre partidas ou marque gols'
              : h.bestTeamByWins
              ? '${_plural(h.bestTeamWins, 'vitória', 'vitórias')} · '
                    '${_plural(h.bestTeamGoals, 'gol', 'gols')}'
              : _plural(h.bestTeamGoals, 'gol', 'gols'),
          color: AppColors.brandLime,
          icon: Icons.emoji_events_rounded,
          teamColor: team?.color,
        ),
        HighlightTile(
          label: 'Artilheiro',
          value: h.topScorers.isEmpty ? 'Ninguém marcou' : names(h.topScorers),
          detail: h.topScorers.isEmpty
              ? null
              : _plural(h.topGoals, 'gol', 'gols'),
          color: AppColors.brandYellow,
          icon: Icons.sports_soccer_rounded,
        ),
        HighlightTile(
          label: 'Mais cartões',
          value: cards.isEmpty ? 'Ninguém levou' : names(cards),
          detail: cards.isEmpty
              ? null
              : cards.length == 1
              ? '${cards.first.yellowCards} CA · ${cards.first.redCards} CV'
              : _plural(cards.first.totalCards, 'cartão', 'cartões'),
          color: AppColors.brandOrange,
          icon: Icons.style_rounded,
        ),
        HighlightTile(
          label: 'Pagamentos',
          value: _plural(h.paid, 'pago', 'pagos'),
          detail: paymentDetail,
          color: AppColors.textPrimary,
          icon: Icons.payments_outlined,
        ),
        HighlightTile(
          label: 'Faltas',
          value: h.absent.isEmpty
              ? 'Ninguém faltou'
              : _plural(h.absent.length, 'falta', 'faltas'),
          detail: h.absent.isEmpty
              ? null
              : h.absent.map((p) => p.name).join(', '),
          color: AppColors.danger,
          icon: Icons.person_off_outlined,
        ),
      ],
    );
  }
}

String _plural(int n, String one, String many) =>
    n == 1 ? '1 $one' : '$n $many';

class HighlightTile extends StatelessWidget {
  const HighlightTile({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.detail,
    this.teamColor,
  });

  final String label;
  final String value;
  final String? detail;
  final Color color;
  final IconData icon;
  final TeamColor? teamColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: teamColor?.background ?? AppColors.surfaceRaised,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: teamColor?.foreground ?? color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: AppTypography.display,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                if (detail != null)
                  Text(detail!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Classificação dos times e partidas encerradas.
class StandingsCard extends StatelessWidget {
  const StandingsCard({super.key, required this.report});

  final PeladaReport report;

  @override
  Widget build(BuildContext context) {
    final table = report.standings;
    final colors = [for (final t in report.teams) t.color];
    const header = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: AppColors.textSecondary,
    );

    Widget cell(String value, {TextStyle? style}) => SizedBox(
      width: 30,
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: style ?? AppTypography.number.copyWith(fontSize: 15),
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(child: Text('TIME', style: header)),
                for (final h in ['J', 'V', 'E', 'D', 'GP', 'GC'])
                  cell(h, style: header),
              ],
            ),
            const Divider(color: AppColors.border),
            for (final TeamStanding s in table)
              SizedBox(
                height: 40,
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors[s.teamIndex].background,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        colors[s.teamIndex].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    cell('${s.played}'),
                    cell(
                      '${s.wins}',
                      style: AppTypography.number.copyWith(
                        fontSize: 15,
                        color: AppColors.brandLime,
                      ),
                    ),
                    cell('${s.draws}'),
                    cell('${s.losses}'),
                    cell('${s.goalsFor}'),
                    cell('${s.goalsAgainst}'),
                  ],
                ),
              ),
            if (report.matches.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Nenhuma partida encerrada ainda. Use o placar na aba Jogo.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else ...[
              const Divider(color: AppColors.border),
              for (var i = 0; i < report.matches.length; i++)
                MatchResultRow(
                  match: report.matches[i].toRecord(),
                  colors: colors,
                  number: i + 1,
                ),
            ],
          ],
        ),
      ),
    );
  }
}
