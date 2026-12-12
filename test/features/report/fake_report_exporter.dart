import 'package:sorteia_time/features/report/application/report_exporter.dart';
import 'package:sorteia_time/features/report/domain/pelada_report.dart';

/// Guarda o que foi pedido em vez de abrir as telas do sistema.
class FakeReportExporter implements ReportExporter {
  final calls = <String>[];
  final reports = <List<PeladaReport>>[];

  @override
  Future<void> sharePdf(PeladaReport report) async {
    calls.add('sharePdf');
    reports.add([report]);
  }

  @override
  Future<void> printPdf(PeladaReport report) async {
    calls.add('printPdf');
    reports.add([report]);
  }

  @override
  Future<void> shareXlsx(List<PeladaReport> list) async {
    calls.add('shareXlsx');
    reports.add(list);
  }

  @override
  Future<void> shareCsv(List<PeladaReport> list) async {
    calls.add('shareCsv');
    reports.add(list);
  }
}
