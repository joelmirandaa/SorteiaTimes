import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sorteia_time/app/app.dart';
import 'package:sorteia_time/features/report/application/report_exporter.dart';
import 'package:sorteia_time/features/report/domain/pelada_report.dart';

import '../../support/fake_history_repository.dart';
import '../../support/finders.dart';
import '../../support/sample_report.dart';
import '../report/fake_report_exporter.dart';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2400);
    view.devicePixelRatio = 3;
  });
  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finder, 200, scrollable: verticalList);
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final older = PeladaReport.fromJson({
    ...sampleReport().toJson(),
    'id': 'older',
    'name': 'Pelada de quinta',
    'date': DateTime(2026, 12, 3).toIso8601String(),
  });

  Future<(FakeHistoryRepository, FakeReportExporter)> open(
    WidgetTester tester,
    List<PeladaReport> saved,
  ) async {
    final repo = FakeHistoryRepository(saved);
    final exporter = FakeReportExporter();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fakeHistory(repo),
          reportExporterProvider.overrideWithValue(exporter),
        ],
        child: const SorteiaTimeApp(),
      ),
    );
    await tester.pumpAndSettle();
    return (repo, exporter);
  }

  testWidgets('sem histórico mostra o aviso', (tester) async {
    await open(tester, []);
    await tester.scrollUntilVisible(
      find.textContaining('Nenhuma pelada ainda'),
      200,
      scrollable: verticalList,
    );
    expect(find.textContaining('Nenhuma pelada ainda'), findsOneWidget);
  });

  testWidgets('lista as peladas, abre o detalhe e exporta', (tester) async {
    final (_, exporter) = await open(tester, [older, sampleReport()]);
    await tester.scrollUntilVisible(
      find.text('Associação Boleragem'),
      200,
      scrollable: verticalList,
    );
    expect(find.text('Pelada de quinta'), findsOneWidget);

    await tap(tester, find.text('Planilha com as 2 peladas'));
    await tap(tester, find.text('Excel (XLSX)'));
    expect(exporter.calls, ['shareXlsx']);
    expect(exporter.reports.single, hasLength(2));

    await tap(tester, find.text('Associação Boleragem'));
    expect(find.text('ASSOCIAÇÃO BOLERAGEM'), findsOneWidget);
    expect(find.text('Destaques do dia'), findsOneWidget);
    await tap(tester, find.text('PDF'));
    await tap(tester, find.text('Compartilhar'));
    expect(exporter.calls.last, 'sharePdf');
    expect(exporter.reports.last.single.id, 'sample');
  });

  testWidgets('excluir pede confirmação e volta para o início', (tester) async {
    final (repo, _) = await open(tester, [older]);
    await tap(tester, find.text('Pelada de quinta'));
    await tap(tester, find.byTooltip('Excluir do histórico'));
    expect(find.text('Excluir pelada?'), findsOneWidget);

    await tap(tester, find.text('Cancelar'));
    expect(repo.saved, hasLength(1));

    await tap(tester, find.byTooltip('Excluir do histórico'));
    await tap(tester, find.text('Excluir'));
    expect(repo.saved, isEmpty);
    expect(find.text('Cola a lista da pelada'), findsOneWidget);
  });
}
