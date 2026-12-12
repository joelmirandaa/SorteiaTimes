import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/pelada_report.dart';
import 'pdf_report.dart';
import 'report_assets.dart';
import 'spreadsheet_report.dart';

/// Gera e entrega os relatórios (PDF, XLSX, CSV). Nos testes é trocado
/// por um falso, porque compartilhar abre telas do sistema.
abstract class ReportExporter {
  Future<void> sharePdf(PeladaReport report);
  Future<void> printPdf(PeladaReport report);
  Future<void> shareXlsx(List<PeladaReport> reports);
  Future<void> shareCsv(List<PeladaReport> reports);
}

final reportExporterProvider = Provider<ReportExporter>(
  (ref) => DeviceReportExporter(),
);

class DeviceReportExporter implements ReportExporter {
  ReportAssets? _assets;

  Future<ReportAssets> get _loaded async =>
      _assets ??= await ReportAssets.load();

  Future<Uint8List> _pdf(PeladaReport report) async =>
      PdfReport(await _loaded).build(report);

  @override
  Future<void> sharePdf(PeladaReport report) async {
    final bytes = await _pdf(report);
    await _share(
      bytes,
      name: '${reportFileName(report)}.pdf',
      mime: 'application/pdf',
      text: '${report.name} - ${formatDate(report.date)}',
    );
  }

  @override
  Future<void> printPdf(PeladaReport report) async {
    final bytes = await _pdf(report);
    await Printing.layoutPdf(
      name: reportFileName(report),
      format: PdfPageFormat.a4.landscape,
      dynamicLayout: false,
      onLayout: (_) async => bytes,
    );
  }

  @override
  Future<void> shareXlsx(List<PeladaReport> reports) async {
    final assets = await _loaded;
    final bytes = SpreadsheetReport(logo: assets.logo).buildXlsx(reports);
    await _share(
      bytes,
      name: '${_spreadsheetName(reports)}.xlsx',
      mime: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
  }

  @override
  Future<void> shareCsv(List<PeladaReport> reports) async {
    final csv = const SpreadsheetReport().buildCsv(reports);
    await _share(
      utf8.encode(csv),
      name: '${_spreadsheetName(reports)}.csv',
      mime: 'text/csv',
    );
  }

  Future<void> _share(
    List<int> bytes, {
    required String name,
    required String mime,
    String? text,
  }) => SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(Uint8List.fromList(bytes), mimeType: mime)],
      fileNameOverrides: [name],
      text: text,
      subject: name,
    ),
  );
}

String _spreadsheetName(List<PeladaReport> reports) => reports.length == 1
    ? reportFileName(reports.first)
    : 'sorteiatime-historico-${reports.length}-peladas';
