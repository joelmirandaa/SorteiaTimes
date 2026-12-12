import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/report/application/pdf_report.dart';
import 'package:sorteia_time/features/report/application/spreadsheet_report.dart';
import 'package:sorteia_time/features/report/domain/pelada_report.dart';

import '../../support/file_assets.dart';
import '../../support/sample_report.dart';

void main() {
  final report = sampleReport();

  test('PDF é gerado com a logo e as fontes da marca', () async {
    final bytes = await PdfReport(fileReportAssets()).build(report);
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(bytes.length, greaterThan(20000));
  });

  test('PDF de pelada vazia (sem sorteio) também sai', () async {
    final empty = PeladaReport(
      id: 'x',
      name: 'Pelada',
      date: DateTime(2026, 1, 2),
      outside: const [ReportPlayer(name: 'Joel')],
    );
    final bytes = await PdfReport(fileReportAssets()).build(empty);
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
  });

  test('nome do arquivo sem acento nem espaço', () {
    expect(
      reportFileName(report),
      'sorteiatime-associacao-boleragem-11-12-2026',
    );
  });

  group('planilha XLSX', () {
    test('uma aba por pelada com nome dd-MM-aaaa', () {
      final bytes = const SpreadsheetReport().buildXlsx([report]);
      final excel = Excel.decodeBytes(bytes);
      expect(excel.tables.keys, ['11-12-2026']);
      final sheet = excel.tables['11-12-2026']!;

      String text(int col, int row) =>
          '${sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row)).value}';
      expect(text(1, 0), 'ASSOCIAÇÃO BOLERAGEM');
      for (var c = 0; c < sheetColumns.length; c++) {
        expect(text(c, headerRows - 1), sheetColumns[c].toUpperCase());
      }
      expect(text(1, headerRows), '★ Joel Marcel Miranda');
      expect(text(2, headerRows), 'Vermelho');
      expect(text(3, headerRows), 'Presente');
      expect(text(7, headerRows), 'Sim');
      expect(text(8, headerRows), 'PIX');
      // Lucas faltou: sem pagamento.
      expect(text(3, headerRows + 4), 'Faltou');
      expect(text(7, headerRows + 4), '—');
      // Linha de total depois dos 6 do Vermelho.
      expect(text(1, headerRows + 6), 'Total Time Vermelho');
      expect(text(4, headerRows + 6), '4');
    });

    test('várias peladas ganham a aba Resumo', () {
      final other = PeladaReport.fromJson(report.toJson());
      final bytes = const SpreadsheetReport().buildXlsx([report, other]);
      final excel = Excel.decodeBytes(bytes);
      expect(excel.tables.keys, ['Resumo', '11-12-2026', '11-12-2026 (2)']);
    });

    test('cabeçalho congelado, filtro e logo', () {
      final logo = fileReportAssets().logo;
      final bytes = SpreadsheetReport(logo: logo).buildXlsx([report]);
      final zip = ZipDecoder().decodeBytes(bytes);
      String file(String name) =>
          utf8.decode(zip.findFile(name)!.content as List<int>);
      final sheet = file('xl/worksheets/sheet1.xml');
      expect(sheet, contains('state="frozen"'));
      expect(sheet, contains('ySplit="7"'));
      expect(sheet, contains('<autoFilter ref="A7:I'));
      expect(sheet, contains('<drawing r:id="rIdLogo"/>'));
      expect(zip.findFile('xl/media/logo.png'), isNotNull);
      expect(file('[Content_Types].xml'), contains('Extension="png"'));
      expect(file('xl/workbook.xml'), contains('_xlnm._FilterDatabase'));
    });
  });

  test('CSV: só os dados, com ; e BOM', () {
    final csv = const SpreadsheetReport().buildCsv([report]);
    expect(csv.startsWith('﻿'), isTrue);
    final lines = csv.substring(1).trim().split('\r\n');
    expect(lines.first, 'Data;Jogador;Time;Presença;Gols;CA;CV;Pago;Forma');
    expect(lines, hasLength(1 + report.allPlayers.length));
    expect(
      lines[1],
      '11/12/2026;★ Joel Marcel Miranda;Vermelho;Presente;3;0;0;Sim;PIX',
    );
    expect(lines.last, '11/12/2026;Leandro;—;Presente;0;0;0;Não;—');
  });

  test('resumo junta o mesmo jogador pelo nome', () {
    final second = PeladaReport(
      id: 'b',
      name: 'Outra',
      date: DateTime(2026, 12, 18),
      outside: const [
        ReportPlayer(name: '  joel marcel  MIRANDA '),
        ReportPlayer(name: 'Lucas'),
      ],
    );
    final totals = summarize([report, second]);
    final joel = totals.firstWhere((t) => t.name == 'Joel Marcel Miranda');
    expect(joel.peladas, 2);
    expect(joel.goals, 3);
    expect(joel.paid, 1);
    expect(joel.pending, 1);
    final lucas = totals.firstWhere((t) => t.name == 'Lucas');
    expect(lucas.peladas, 2);
    expect(lucas.absences, 1);
    // Ordem: mais gols primeiro.
    expect(totals.first.goals, 3);
  });
}
