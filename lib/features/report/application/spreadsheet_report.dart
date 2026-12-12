import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:csv/csv.dart';
import 'package:excel/excel.dart';

import '../../../app/theme/app_colors.dart';
import '../../players/domain/player_stats.dart';
import '../domain/pelada_report.dart';
import 'xlsx_extras.dart';

/// Colunas da planilha e do CSV (docs/DESIGN.md, seção 7.9).
const sheetColumns = [
  'Data',
  'Jogador',
  'Time',
  'Presença',
  'Gols',
  'CA',
  'CV',
  'Pago',
  'Forma',
];
const _widths = [12.0, 24.0, 14.0, 12.0, 8.0, 6.0, 6.0, 8.0, 12.0];

const summaryColumns = [
  'Jogador',
  'Peladas',
  'Presenças',
  'Faltas',
  'Gols',
  'CA',
  'CV',
  'Pagos',
  'Pendentes',
];
const _summaryWidths = [24.0, 10.0, 11.0, 9.0, 8.0, 6.0, 6.0, 8.0, 11.0];

/// Primeira linha de dados (as 7 de cima são cabeçalho).
const headerRows = 7;

/// Gera a planilha XLSX: uma aba por pelada e, se tiver mais de uma,
/// a aba "Resumo" com o total por jogador.
class SpreadsheetReport {
  const SpreadsheetReport({this.logo});

  /// `logo.png` para o canto do cabeçalho (fica de fora se for nulo).
  final Uint8List? logo;

  Uint8List buildXlsx(List<PeladaReport> reports) {
    assert(reports.isNotEmpty);
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet()!;
    final sheets = <SheetExtras>[];

    final ordered = [...reports]..sort((a, b) => a.date.compareTo(b.date));
    if (ordered.length > 1) {
      sheets.add(_buildSummary(excel, ordered));
    }
    final used = <String>{'Resumo'};
    for (final report in ordered) {
      var name = _sheetDate(report.date);
      for (var i = 2; used.contains(name); i++) {
        name = '${_sheetDate(report.date)} ($i)';
      }
      used.add(name);
      sheets.add(_buildPelada(excel, name, report));
    }

    excel.setDefaultSheet(sheets.first.name);
    excel.delete(defaultSheet);
    final bytes = Uint8List.fromList(excel.encode()!);
    return addXlsxExtras(bytes, sheets: sheets, logo: logo);
  }

  /// CSV: só os dados (sem cores, sem logo), separado por ";" e com BOM
  /// para abrir certinho no Excel em português.
  String buildCsv(List<PeladaReport> reports) {
    final ordered = [...reports]..sort((a, b) => a.date.compareTo(b.date));
    return Csv.excel().encode([
      sheetColumns,
      for (final report in ordered)
        for (final p in _orderedPlayers(report)) _rowValues(report, p),
    ]);
  }

  SheetExtras _buildPelada(Excel excel, String name, PeladaReport report) {
    final sheet = excel[name];
    final teams = report.teams.length;
    _header(
      sheet,
      title: report.name.toUpperCase(),
      subtitle: teams == 0
          ? 'Ficha de controle da pelada • '
                '${report.allPlayers.length} jogadores'
          : 'Ficha de controle da pelada • $teams '
                '${teams == 1 ? 'time' : 'times'} / '
                '${report.playersPerTeam} jogadores',
      date: '${formatDate(report.date)}\n${weekdayName(report.date)}',
      columns: sheetColumns,
      widths: _widths,
    );

    var row = headerRows;
    void groupRows(String label, List<ReportPlayer> players) {
      if (players.isEmpty) return;
      for (final p in players) {
        _playerRow(sheet, row++, report, p);
      }
      _totalRow(sheet, row++, label, players);
    }

    for (final team in report.teams) {
      groupRows('Total ${team.name}', team.players);
    }
    groupRows(
      report.teams.isEmpty ? 'Total' : 'Total fora do sorteio',
      report.outside,
    );

    return SheetExtras(
      name: name,
      columns: sheetColumns.length,
      lastRow: row,
      headerRow: headerRows,
    );
  }

  SheetExtras _buildSummary(Excel excel, List<PeladaReport> reports) {
    final sheet = excel['Resumo'];
    final totals = summarize(reports);
    final first = reports.first.date;
    final last = reports.last.date;
    _header(
      sheet,
      title: 'RESUMO DAS PELADAS',
      subtitle: '${reports.length} peladas • ${totals.length} jogadores',
      date: '${formatDate(first)}\na ${formatDate(last)}',
      columns: summaryColumns,
      widths: _summaryWidths,
    );

    final topGoals = totals.fold(0, (m, t) => t.goals > m ? t.goals : m);
    final topAbsences = totals.fold(
      0,
      (m, t) => t.absences > m ? t.absences : m,
    );

    var row = headerRows;
    for (final t in totals) {
      final fill = topGoals > 0 && t.goals == topGoals
          ? AppColors.brandYellow
          : topAbsences > 0 && t.absences == topAbsences
          ? AppColors.docAbsentTint
          : null;
      final values = <CellValue>[
        TextCellValue(t.name),
        IntCellValue(t.peladas),
        IntCellValue(t.presences),
        IntCellValue(t.absences),
        IntCellValue(t.goals),
        IntCellValue(t.yellowCards),
        IntCellValue(t.redCards),
        IntCellValue(t.paid),
        IntCellValue(t.pending),
      ];
      final colors = [
        AppColors.docText,
        AppColors.docText,
        AppColors.success,
        AppColors.danger,
        AppColors.docText,
        AppColors.warning,
        AppColors.danger,
        AppColors.success,
        t.pending > 0 ? AppColors.danger : AppColors.docText,
      ];
      for (var c = 0; c < values.length; c++) {
        _cell(
          sheet,
          c,
          row,
          values[c],
          _style(
            color: fill == null ? colors[c] : AppColors.docText,
            bold: c == 0 || fill != null,
            fill: fill ?? (row.isOdd ? AppColors.docZebra : null),
            center: c > 0,
          ),
        );
      }
      row++;
    }
    return SheetExtras(
      name: 'Resumo',
      columns: summaryColumns.length,
      lastRow: row,
      headerRow: headerRows,
    );
  }

  /// Linhas 1–4 pretas com nome/subtítulo/data, linha 5 verde e
  /// cabeçalho das colunas na linha 7.
  void _header(
    Sheet sheet, {
    required String title,
    required String subtitle,
    required String date,
    required List<String> columns,
    required List<double> widths,
  }) {
    final last = columns.length - 1;
    for (var c = 0; c < columns.length; c++) {
      sheet.setColumnWidth(c, widths[c]);
      for (var r = 0; r < 4; r++) {
        _cell(sheet, c, r, null, _style(fill: AppColors.bg));
      }
      _cell(sheet, c, 4, null, _style(fill: AppColors.brandGreen));
    }
    for (var r = 0; r < 4; r++) {
      sheet.setRowHeight(r, 18);
    }
    sheet.setRowHeight(4, 4);
    sheet.setRowHeight(5, 8);
    sheet.setRowHeight(6, 20);

    _merged(
      sheet,
      CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 0),
      CellIndex.indexByColumnRow(columnIndex: last - 2, rowIndex: 1),
      TextCellValue(title),
      _style(
        color: AppColors.textPrimary,
        fill: AppColors.bg,
        bold: true,
        size: 16,
        bottom: true,
      ),
    );
    _merged(
      sheet,
      CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 2),
      CellIndex.indexByColumnRow(columnIndex: last - 2, rowIndex: 3),
      TextCellValue(subtitle),
      _style(color: AppColors.brandSilver, fill: AppColors.bg, top: true),
    );
    _merged(
      sheet,
      CellIndex.indexByColumnRow(columnIndex: last - 1, rowIndex: 0),
      CellIndex.indexByColumnRow(columnIndex: last, rowIndex: 3),
      TextCellValue(date),
      _style(
        color: AppColors.brandLime,
        fill: AppColors.bg,
        bold: true,
        size: 12,
        center: true,
        wrap: true,
      ),
    );

    for (var c = 0; c < columns.length; c++) {
      _cell(
        sheet,
        c,
        headerRows - 1,
        TextCellValue(columns[c].toUpperCase()),
        _style(
          color: AppColors.docTextMuted,
          fill: AppColors.docHeaderBg,
          bold: true,
          center: c >= 4 || (columns == summaryColumns && c > 0),
        ),
      );
    }
  }

  void _playerRow(Sheet sheet, int row, PeladaReport report, ReportPlayer p) {
    final values = _rowValues(report, p);
    final zebra = row.isOdd ? AppColors.docZebra : null;
    final absent = p.isAbsent;
    final team = p.team;

    final presenceColor = switch (p.presence) {
      Presence.present => AppColors.success,
      Presence.absent => AppColors.danger,
      Presence.unmarked => AppColors.docEmpty,
    };
    final payColor = absent
        ? AppColors.docEmpty
        : p.payment.isPaid
        ? AppColors.docText
        : AppColors.danger;
    final formColor = switch (p.payment) {
      _ when absent => AppColors.docEmpty,
      Payment.pix => AppColors.success,
      Payment.cash => AppColors.info,
      Payment.unpaid => AppColors.docEmpty,
    };

    final styles = [
      _style(fill: zebra, color: AppColors.docTextMuted, date: true),
      _style(fill: zebra, bold: true),
      team == null
          ? _style(fill: zebra, color: AppColors.docEmpty)
          : _style(
              fill: team.background,
              color: team.foreground,
              bold: true,
              center: true,
            ),
      _style(fill: zebra, color: presenceColor, bold: true),
      _style(fill: zebra, center: true, bold: true),
      _style(fill: zebra, center: true, color: AppColors.warning, bold: true),
      _style(fill: zebra, center: true, color: AppColors.danger, bold: true),
      _style(fill: zebra, center: true, color: payColor, bold: true),
      _style(fill: zebra, color: formColor, bold: true),
    ];

    for (var c = 0; c < values.length; c++) {
      final v = values[c];
      final CellValue value = switch (c) {
        0 => DateCellValue(
          year: report.date.year,
          month: report.date.month,
          day: report.date.day,
        ),
        4 || 5 || 6 when v is int => IntCellValue(v),
        _ => TextCellValue('$v'),
      };
      _cell(sheet, c, row, value, styles[c]);
    }
  }

  void _totalRow(Sheet sheet, int row, String label, List<ReportPlayer> ps) {
    final present = ps.where((p) => !p.isAbsent).toList();
    int sum(int Function(ReportPlayer) f) => ps.fold(0, (s, p) => s + f(p));
    final paid = present.where((p) => p.payment.isPaid).length;
    final values = <CellValue?>[
      null,
      TextCellValue(label),
      null,
      TextCellValue('${present.length}/${ps.length}'),
      IntCellValue(sum((p) => p.goals)),
      IntCellValue(sum((p) => p.yellowCards)),
      IntCellValue(sum((p) => p.redCards)),
      TextCellValue('$paid/${present.length}'),
      null,
    ];
    final colors = [
      AppColors.docText,
      AppColors.docText,
      AppColors.docText,
      AppColors.docTextMuted,
      AppColors.docText,
      AppColors.warning,
      AppColors.danger,
      AppColors.docTextMuted,
      AppColors.docText,
    ];
    for (var c = 0; c < values.length; c++) {
      _cell(
        sheet,
        c,
        row,
        values[c],
        _style(
          fill: AppColors.docHeaderBg,
          color: colors[c],
          bold: true,
          center: c >= 3 && c <= 7,
          top: true,
        ),
      );
    }
  }

  void _cell(Sheet sheet, int col, int row, CellValue? value, CellStyle s) {
    sheet.updateCell(
      CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row),
      value,
      cellStyle: s,
    );
  }

  void _merged(
    Sheet sheet,
    CellIndex start,
    CellIndex end,
    CellValue value,
    CellStyle style,
  ) {
    sheet.merge(start, end, customValue: value);
    sheet.updateCell(start, value, cellStyle: style);
  }

  static ExcelColor _x(Color color) => ExcelColor.fromHexString(
    color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase(),
  );

  CellStyle _style({
    Color color = AppColors.docText,
    Color? fill,
    bool bold = false,
    int size = 10,
    bool center = false,
    bool wrap = false,
    bool date = false,
    bool top = false,
    bool bottom = false,
  }) {
    final dark = fill == AppColors.bg || fill == AppColors.brandGreen;
    final line = Border(
      borderStyle: BorderStyle.Thin,
      borderColorHex: _x(AppColors.docBorder),
    );
    return CellStyle(
      fontColorHex: _x(color),
      backgroundColorHex: fill == null ? ExcelColor.none : _x(fill),
      fontFamily: 'Arial',
      fontSize: size,
      bold: bold,
      horizontalAlign: center ? HorizontalAlign.Center : HorizontalAlign.Left,
      verticalAlign: top
          ? VerticalAlign.Top
          : bottom
          ? VerticalAlign.Bottom
          : VerticalAlign.Center,
      textWrapping: wrap ? TextWrapping.WrapText : null,
      leftBorder: dark ? null : line,
      rightBorder: dark ? null : line,
      topBorder: dark ? null : line,
      bottomBorder: dark ? null : line,
      numberFormat: date
          ? const CustomDateTimeNumFormat(formatCode: 'dd/mm/yyyy')
          : NumFormat.standard_0,
    );
  }
}

/// Valores de uma linha (planilha e CSV).
List<Object> _rowValues(PeladaReport report, ReportPlayer p) {
  final absent = p.isAbsent;
  return [
    formatDate(report.date),
    p.isStar ? '★ ${p.name}' : p.name,
    p.team?.label ?? '—',
    switch (p.presence) {
      Presence.present => 'Presente',
      Presence.absent => 'Faltou',
      Presence.unmarked => '—',
    },
    p.goals,
    p.yellowCards,
    p.redCards,
    absent ? '—' : (p.payment.isPaid ? 'Sim' : 'Não'),
    switch (p.payment) {
      _ when absent => '—',
      Payment.pix => 'PIX',
      Payment.cash => 'Dinheiro',
      Payment.unpaid => '—',
    },
  ];
}

List<ReportPlayer> _orderedPlayers(PeladaReport report) => [
  for (final t in report.teams) ...t.players,
  ...report.outside,
];

String _sheetDate(DateTime d) => formatDate(d).replaceAll('/', '-');

/// Total de um jogador em várias peladas (aba Resumo).
class PlayerTotals {
  PlayerTotals(this.name);

  final String name;
  int peladas = 0;
  int presences = 0;
  int absences = 0;
  int goals = 0;
  int yellowCards = 0;
  int redCards = 0;
  int paid = 0;
  int pending = 0;
}

/// Junta os jogadores pelo nome (sem diferenciar maiúsculas e espaços).
/// Ordena por gols, presenças e nome.
List<PlayerTotals> summarize(List<PeladaReport> reports) {
  final byKey = <String, PlayerTotals>{};
  for (final report in reports) {
    for (final p in report.allPlayers) {
      final key = p.name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
      final t = byKey.putIfAbsent(key, () => PlayerTotals(p.name.trim()));
      t.peladas++;
      if (p.isAbsent) {
        t.absences++;
        continue;
      }
      if (p.presence == Presence.present) t.presences++;
      t.goals += p.goals;
      t.yellowCards += p.yellowCards;
      t.redCards += p.redCards;
      if (p.payment.isPaid) {
        t.paid++;
      } else {
        t.pending++;
      }
    }
  }
  return byKey.values.toList()..sort((a, b) {
    final byGoals = b.goals.compareTo(a.goals);
    if (byGoals != 0) return byGoals;
    final byPresence = b.presences.compareTo(a.presences);
    if (byPresence != 0) return byPresence;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
}
