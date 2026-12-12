import 'dart:typed_data';

import 'package:material_ui/material_ui.dart' show Color;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/team_colors.dart';
import '../../players/domain/player_stats.dart';
import '../domain/pelada_report.dart';
import 'report_assets.dart';

/// Relatório PDF da pelada: ficha de controle fiel ao `docs/logo/modelo.pdf`
/// com a logo e as cores da marca (docs/DESIGN.md, seções 7.8 e 15).
class PdfReport {
  PdfReport(this.assets)
    : _inter = pw.Font.ttf(assets.interRegular),
      _interBold = pw.Font.ttf(assets.interBold),
      _saira = pw.Font.ttf(assets.sairaBold),
      _sairaBlack = pw.Font.ttf(assets.sairaExtraBold);

  final ReportAssets assets;
  final pw.Font _inter;
  final pw.Font _interBold;
  final pw.Font _saira;
  final pw.Font _sairaBlack;

  static const _side = 36.0;
  static const _tablesPerRow = 3;
  static const _rowHeight = 21.0;

  Future<Uint8List> build(PeladaReport report) async {
    final doc = pw.Document(
      title: '${report.name} - ${formatDate(report.date)}',
      author: 'SorteiaTime',
      creator: 'SorteiaTime',
    );
    final logo = pw.MemoryImage(assets.logo);
    final icon = pw.MemoryImage(assets.icon);

    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: pw.EdgeInsets.zero,
          theme: pw.ThemeData.withFont(base: _inter, bold: _interBold),
        ),
        header: (context) => _topStrip(report),
        footer: (context) => _footer(context, icon),
        build: (context) => [
          _padded(_header(report, logo)),
          pw.SizedBox(height: 16),
          for (final row in _tableRows(report)) ...[
            _padded(row),
            pw.SizedBox(height: 12),
          ],
          _padded(_highlights(report.highlights)),
          pw.SizedBox(height: 10),
          _padded(_legend()),
        ],
      ),
    );
    return doc.save();
  }

  pw.Widget _padded(pw.Widget child) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(horizontal: _side),
    child: child,
  );

  // Faixa fina preta com blocos nas cores dos times.
  pw.Widget _topStrip(PeladaReport report) {
    final colors = report.teams.isEmpty
        ? [TeamColor.vermelho, TeamColor.amarelo, TeamColor.azul]
        : report.teams.map((t) => t.color).take(8).toList();
    return pw.Container(
      height: 16,
      color: _c(AppColors.bg),
      margin: const pw.EdgeInsets.only(bottom: 22),
      child: pw.Row(
        children: [
          pw.Spacer(),
          for (final color in colors)
            pw.Container(width: 56, color: _c(color.background)),
        ],
      ),
    );
  }

  pw.Widget _header(PeladaReport report, pw.ImageProvider logo) {
    final teamCount = report.teams.length;
    final subtitle = teamCount == 0
        ? 'FICHA DE CONTROLE DA PELADA • ${report.allPlayers.length} JOGADORES'
        : 'FICHA DE CONTROLE DA PELADA • $teamCount '
              '${teamCount == 1 ? 'TIME' : 'TIMES'} / '
              '${report.playersPerTeam} JOGADORES';

    return pw.Column(
      children: [
        pw.Container(
          height: 78,
          color: _c(AppColors.bg),
          child: pw.Row(
            children: [
              pw.SizedBox(width: 16),
              pw.Image(logo, height: 64, width: 64),
              pw.SizedBox(width: 14),
              pw.Expanded(
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      report.name.toUpperCase(),
                      maxLines: 1,
                      style: pw.TextStyle(
                        font: _sairaBlack,
                        fontSize: 24,
                        color: _c(AppColors.textPrimary),
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      subtitle,
                      style: pw.TextStyle(
                        font: _inter,
                        fontSize: 10,
                        color: _c(AppColors.brandSilver),
                      ),
                    ),
                  ],
                ),
              ),
              pw.Container(
                width: 170,
                decoration: pw.BoxDecoration(
                  color: _c(AppColors.surface),
                  border: pw.Border(
                    left: pw.BorderSide(
                      color: _c(AppColors.brandLime),
                      width: 3,
                    ),
                  ),
                ),
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    _label('DATA DA PARTIDA', AppColors.textSecondary),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      formatDate(report.date),
                      style: pw.TextStyle(
                        font: _sairaBlack,
                        fontSize: 20,
                        color: _c(AppColors.brandLime),
                      ),
                    ),
                    _label(
                      weekdayName(report.date).toUpperCase(),
                      AppColors.brandSilver,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        pw.Container(height: 3, color: _c(AppColors.brandGreen)),
      ],
    );
  }

  pw.Widget _label(String text, Color color) => pw.Text(
    text,
    style: pw.TextStyle(font: _interBold, fontSize: 7, color: _c(color)),
  );

  /// Até 3 tabelas por linha: times, rodízio e quem ficou fora.
  List<pw.Widget> _tableRows(PeladaReport report) {
    final tables = <pw.Widget>[
      for (final team in report.teams)
        _table(
          title: team.name.toUpperCase(),
          band: team.color.background,
          bandText: team.color.foreground,
          accent: team.color.background,
          players: team.starters,
          count: team.starters.length,
          tag: team.isIncomplete ? 'INCOMPLETO' : null,
        ),
    ];
    final reserves = [for (final t in report.teams) ...t.reserves];
    if (reserves.isNotEmpty) {
      tables.add(
        _table(
          title: 'RODÍZIO',
          band: AppColors.brandOrange,
          bandText: AppColors.onBrandGreen,
          accent: AppColors.brandOrange,
          players: reserves,
          count: reserves.length,
          showTeam: true,
        ),
      );
    }
    if (report.outside.isNotEmpty) {
      tables.add(
        _table(
          title: report.teams.isEmpty ? 'JOGADORES' : 'FORA DO SORTEIO',
          band: AppColors.docTextMuted,
          bandText: AppColors.textPrimary,
          accent: AppColors.docTextMuted,
          players: report.outside,
          count: report.outside.length,
        ),
      );
    }

    return [
      for (var i = 0; i < tables.length; i += _tablesPerRow)
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            for (var j = 0; j < _tablesPerRow; j++) ...[
              if (j > 0) pw.SizedBox(width: 12),
              pw.Expanded(
                child: i + j < tables.length ? tables[i + j] : pw.SizedBox(),
              ),
            ],
          ],
        ),
    ];
  }

  static const _flex = [27, 7, 6, 6, 22, 22];

  pw.Widget _table({
    required String title,
    required Color band,
    required Color bandText,
    required Color accent,
    required List<ReportPlayer> players,
    required int count,
    String? tag,
    bool showTeam = false,
  }) {
    final headers = ['JOGADOR', 'GOL', 'CA', 'CV', 'PAGTO.', 'PRESENÇA'];
    final headerColors = [
      AppColors.docTextMuted,
      AppColors.docTextMuted,
      AppColors.warning,
      AppColors.danger,
      AppColors.docTextMuted,
      AppColors.docTextMuted,
    ];

    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _c(AppColors.docBorder), width: 0.5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            height: 24,
            color: _c(band),
            padding: const pw.EdgeInsets.symmetric(horizontal: 10),
            child: pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    title,
                    maxLines: 1,
                    style: pw.TextStyle(
                      font: _saira,
                      fontSize: 12,
                      color: _c(bandText),
                    ),
                  ),
                ),
                if (tag != null) ...[
                  pw.Text(
                    tag,
                    style: pw.TextStyle(
                      font: _interBold,
                      fontSize: 7,
                      color: _c(bandText),
                    ),
                  ),
                  pw.SizedBox(width: 8),
                ],
                pw.Text(
                  count == 1 ? '1 JOGADOR' : '$count JOGADORES',
                  style: pw.TextStyle(
                    font: _interBold,
                    fontSize: 7,
                    color: _c(bandText),
                  ),
                ),
              ],
            ),
          ),
          pw.Container(
            height: 18,
            decoration: pw.BoxDecoration(
              color: _c(AppColors.docHeaderBg),
              border: pw.Border(
                bottom: pw.BorderSide(color: _c(accent), width: 1),
              ),
            ),
            child: pw.Row(
              children: [
                for (var i = 0; i < headers.length; i++)
                  pw.Expanded(
                    flex: _flex[i],
                    child: pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 3),
                      child: pw.Text(
                        headers[i],
                        maxLines: 1,
                        softWrap: false,
                        textAlign: i >= 1 && i <= 3
                            ? pw.TextAlign.center
                            : pw.TextAlign.left,
                        style: pw.TextStyle(
                          font: _interBold,
                          fontSize: 7,
                          color: _c(headerColors[i]),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          for (var i = 0; i < players.length; i++)
            _playerRow(players[i], zebra: i.isOdd, showTeam: showTeam),
        ],
      ),
    );
  }

  pw.Widget _playerRow(
    ReportPlayer p, {
    required bool zebra,
    required bool showTeam,
  }) {
    final absent = p.isAbsent;
    final dash = pw.Text(
      '—',
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(
        font: _interBold,
        fontSize: 8,
        color: _c(AppColors.docEmpty),
      ),
    );

    pw.Widget number(int value, Color color) => absent
        ? dash
        : pw.Text(
            '$value',
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              font: _interBold,
              fontSize: 8,
              color: _c(color),
            ),
          );

    final pay = absent
        ? pw.Align(alignment: pw.Alignment.centerLeft, child: dash)
        : switch (p.payment) {
            Payment.pix => _status('PIX', AppColors.success),
            Payment.cash => _status('DINHEIRO', AppColors.info),
            Payment.unpaid => _status(
              'NÃO PAGO',
              AppColors.danger,
              icon: _crossSvg,
            ),
          };
    final presence = switch (p.presence) {
      Presence.present => _status(
        'PRESENTE',
        AppColors.success,
        icon: _checkSvg,
      ),
      Presence.absent => _status('FALTOU', AppColors.danger, icon: _crossSvg),
      Presence.unmarked => pw.Align(
        alignment: pw.Alignment.centerLeft,
        child: dash,
      ),
    };

    final cells = <pw.Widget>[
      pw.Row(
        children: [
          if (showTeam && p.team != null) ...[
            pw.Container(width: 6, height: 6, color: _c(p.team!.background)),
            pw.SizedBox(width: 4),
          ],
          if (p.isStar) ...[
            _svg(_starSvg, AppColors.brandYellow, 8),
            pw.SizedBox(width: 3),
          ],
          pw.Expanded(
            child: pw.Text(
              p.name,
              maxLines: 1,
              style: pw.TextStyle(
                font: _interBold,
                fontSize: 8,
                color: _c(AppColors.docText),
              ),
            ),
          ),
        ],
      ),
      number(p.goals, AppColors.docText),
      number(p.yellowCards, AppColors.warning),
      number(p.redCards, AppColors.danger),
      pay,
      presence,
    ];

    return pw.Container(
      height: _rowHeight,
      decoration: pw.BoxDecoration(
        color: zebra ? _c(AppColors.docZebra) : null,
        border: pw.Border(
          bottom: pw.BorderSide(color: _c(AppColors.docBorder), width: 0.5),
        ),
      ),
      child: pw.Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            pw.Expanded(
              flex: _flex[i],
              child: pw.Padding(
                padding: const pw.EdgeInsets.symmetric(horizontal: 3),
                child: cells[i],
              ),
            ),
        ],
      ),
    );
  }

  pw.Widget _status(String text, Color color, {String? icon}) => pw.Row(
    children: [
      if (icon != null) ...[_svg(icon, color, 7), pw.SizedBox(width: 2)],
      pw.Flexible(
        child: pw.Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: pw.TextStyle(
            font: _interBold,
            fontSize: 6.5,
            color: _c(color),
          ),
        ),
      ),
    ],
  );

  /// Destaques do dia: 5 blocos sobre o preto da marca.
  pw.Widget _highlights(ReportHighlights h) {
    String names(List<ReportPlayer> players) {
      final list = players.map((p) => p.name).toList();
      if (list.length <= 2) return list.join(' e ');
      return '${list.take(2).join(', ')} +${list.length - 2}';
    }

    String plural(int n, String one, String many) =>
        n == 1 ? '1 $one' : '$n $many';

    final team = h.bestTeam;
    final cards = h.mostCards;
    final money = h.totalPix == null
        ? ''
        : '\n${formatMoney(h.totalPix! + h.totalCash!)} arrecadados';

    final blocks = [
      _block(
        'TIME VENCEDOR',
        team == null ? '—' : team.name.toUpperCase(),
        team == null
            ? 'SEM PARTIDAS'
            : h.bestTeamByWins
            ? '${plural(h.bestTeamWins, 'VITÓRIA', 'VITÓRIAS')} · '
                  '${plural(h.bestTeamGoals, 'GOL', 'GOLS')}'
            : plural(h.bestTeamGoals, 'GOL', 'GOLS'),
        AppColors.brandLime,
        dot: team?.color.background,
      ),
      _block(
        'ARTILHEIRO',
        h.topScorers.isEmpty ? '—' : names(h.topScorers),
        h.topScorers.isEmpty
            ? 'NINGUÉM MARCOU'
            : plural(h.topGoals, 'GOL', 'GOLS'),
        AppColors.brandYellow,
      ),
      _block(
        'MAIS CARTÕES',
        cards.isEmpty ? '—' : names(cards),
        cards.isEmpty
            ? 'NINGUÉM LEVOU'
            : cards.length == 1
            ? '${cards.first.yellowCards} CA · ${cards.first.redCards} CV'
            : plural(cards.first.totalCards, 'CARTÃO', 'CARTÕES'),
        AppColors.brandOrange,
      ),
      _block(
        'PAGAMENTOS',
        plural(h.paid, 'PAGO', 'PAGOS'),
        '${h.pix} PIX / ${h.cash} DINHEIRO · '
            '${plural(h.pending.length, 'PENDENTE', 'PENDENTES')}$money',
        AppColors.textPrimary,
      ),
      _block(
        'FALTAS',
        h.absent.isEmpty
            ? 'NINGUÉM'
            : plural(h.absent.length, 'FALTA', 'FALTAS'),
        h.absent.isEmpty
            ? 'TODO MUNDO FOI'
            : h.absent.map((p) => p.name).join(', '),
        AppColors.docAbsentOnDark,
      ),
    ];

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: pw.BoxDecoration(
        color: _c(AppColors.bg),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < blocks.length; i++) ...[
            if (i > 0)
              pw.Container(width: 0.5, height: 40, color: _c(AppColors.border)),
            pw.Expanded(child: blocks[i]),
          ],
        ],
      ),
    );
  }

  pw.Widget _block(
    String label,
    String value,
    String detail,
    Color color, {
    Color? dot,
  }) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(horizontal: 8),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _label(label, AppColors.textSecondary),
        pw.SizedBox(height: 3),
        pw.Row(
          children: [
            if (dot != null) ...[
              pw.Container(
                width: 8,
                height: 8,
                decoration: pw.BoxDecoration(
                  color: _c(dot),
                  shape: pw.BoxShape.circle,
                ),
              ),
              pw.SizedBox(width: 4),
            ],
            pw.Flexible(
              child: pw.Text(
                value,
                maxLines: 2,
                style: pw.TextStyle(
                  font: _saira,
                  fontSize: 13,
                  color: _c(color),
                ),
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          detail.toUpperCase(),
          maxLines: 3,
          style: pw.TextStyle(
            font: _interBold,
            fontSize: 6.5,
            color: _c(AppColors.brandSilver),
          ),
        ),
      ],
    ),
  );

  pw.Widget _legend() => pw.Container(
    padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: pw.BoxDecoration(
      color: _c(AppColors.docHeaderBg),
      border: pw.Border.all(color: _c(AppColors.docBorder), width: 0.5),
    ),
    child: pw.RichText(
      text: pw.TextSpan(
        style: pw.TextStyle(
          font: _inter,
          fontSize: 7,
          color: _c(AppColors.docTextMuted),
        ),
        children: [
          pw.TextSpan(
            text: 'CA',
            style: pw.TextStyle(font: _interBold),
          ),
          const pw.TextSpan(text: ' = cartão amarelo     '),
          pw.TextSpan(
            text: 'CV',
            style: pw.TextStyle(font: _interBold),
          ),
          const pw.TextSpan(text: ' = cartão vermelho'),
        ],
      ),
    ),
  );

  pw.Widget _footer(pw.Context context, pw.ImageProvider icon) {
    final style = pw.TextStyle(
      font: _interBold,
      fontSize: 7,
      color: _c(AppColors.docTextMuted),
    );
    return pw.Padding(
      padding: const pw.EdgeInsets.fromLTRB(_side, 8, _side, 16),
      child: pw.Container(
        padding: const pw.EdgeInsets.only(top: 8),
        decoration: pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(color: _c(AppColors.docBorder), width: 0.5),
          ),
        ),
        child: pw.Row(
          children: [
            pw.Text('DESENVOLVIDO POR JOEL M. MIRANDA', style: style),
            pw.Spacer(),
            if (context.pagesCount > 1) ...[
              pw.Text(
                '${context.pageNumber}/${context.pagesCount}',
                style: style,
              ),
              pw.SizedBox(width: 16),
            ],
            pw.Image(icon, height: 12, width: 12),
            pw.SizedBox(width: 6),
            pw.Text('SORTEIATIME  •  CONTROLE DA PELADA', style: style),
          ],
        ),
      ),
    );
  }

  pw.Widget _svg(String path, Color color, double size) => pw.SvgImage(
    svg:
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
        '<path fill="${_hex(color)}" d="$path"/></svg>',
    width: size,
    height: size,
  );

  static const _starSvg =
      'M12 17.27L18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24'
      'l5.46 4.73L5.82 21z';
  static const _checkSvg = 'M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z';
  static const _crossSvg =
      'M19 6.41L17.59 5 12 10.59 6.41 5 5 6.41 10.59 12 5 17.59 6.41 19 12 '
      '13.41 17.59 19 19 17.59 13.41 12z';

  static PdfColor _c(Color color) => PdfColor.fromInt(color.toARGB32());

  static String _hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}

/// "sorteiatime-pelada-de-sexta-11-12-2026".
String reportFileName(PeladaReport report) {
  const accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'é': 'e', 'ê': 'e', 'í': 'i', //
    'ó': 'o', 'ô': 'o', 'õ': 'o', 'ú': 'u', 'ü': 'u', 'ç': 'c',
  };
  final slug = report.name
      .toLowerCase()
      .split('')
      .map((c) => accents[c] ?? c)
      .join()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final d = report.date;
  final date =
      '${d.day.toString().padLeft(2, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-${d.year}';
  return 'sorteiatime-${slug.isEmpty ? 'pelada' : slug}-$date';
}
