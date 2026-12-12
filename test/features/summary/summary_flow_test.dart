import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sorteia_time/app/app.dart';
import 'package:sorteia_time/features/draw/application/draw_controller.dart';
import 'package:sorteia_time/features/match/application/match_alarm.dart';
import 'package:sorteia_time/features/pelada/application/pelada_controller.dart';
import 'package:sorteia_time/features/players/application/player_stats_controller.dart';
import 'package:sorteia_time/features/players/domain/player_stats.dart';
import 'package:sorteia_time/features/report/application/report_exporter.dart';

import '../../support/finders.dart';
import '../match/fake_match_alarm.dart';
import '../report/fake_report_exporter.dart';
import '../../support/fake_history_repository.dart';

void main() {
  // Tela de celular: 360 x 800 dp.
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

  /// 4 jogadores (2 times de 2) com algumas marcações, na aba Resumo.
  late FakeReportExporter exporter;
  late FakeHistoryRepository history;

  Future<ProviderContainer> openSummary(WidgetTester tester) async {
    exporter = FakeReportExporter();
    history = FakeHistoryRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          matchAlarmProvider.overrideWithValue(FakeMatchAlarm()),
          reportExporterProvider.overrideWithValue(exporter),
          fakeHistory(history),
        ],
        child: const SorteiaTimeApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText),
      '1. Joel\n2. Miguel\n3. Arthur\n4. Lucas',
    );
    await tap(tester, find.text('Continuar'));
    await tap(tester, find.text('Configurar sorteio'));
    final c = ProviderScope.containerOf(
      tester.element(find.byType(SorteiaTimeApp)),
    );
    c.read(drawConfigProvider.notifier)
      ..setTeamCount(2)
      ..setPlayersPerTeam(2);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Sortear'));
    final stats = c.read(playerStatsProvider.notifier);
    stats.addGoal(0);
    stats.addGoal(0);
    stats.setPayment(0, Payment.pix);
    stats.addCard(1, CardType.yellow);
    await tap(tester, find.text('Resumo'));
    return c;
  }

  testWidgets('mostra os destaques do dia', (tester) async {
    await openSummary(tester);
    expect(find.text('PELADA'), findsOneWidget);
    expect(find.text('Destaques do dia'), findsOneWidget);
    expect(find.text('Joel'), findsOneWidget); // artilheiro
    expect(find.text('2 gols'), findsWidgets);
    expect(find.text('Miguel'), findsOneWidget); // mais cartões
    expect(find.text('1 pago'), findsOneWidget);
  });

  testWidgets('muda nome e valor por pessoa', (tester) async {
    final c = await openSummary(tester);
    await tap(tester, find.byTooltip('Mudar o nome da pelada'));
    await tester.enterText(find.byType(TextField), 'Pelada de sexta');
    await tap(tester, find.text('Salvar'));
    expect(find.text('PELADA DE SEXTA'), findsOneWidget);

    await tap(tester, find.text('Definir'));
    await tester.enterText(find.byType(TextField), '12,50');
    await tap(tester, find.text('Salvar'));
    expect(c.read(peladaProvider).pricePerPerson, 12.5);
    expect(find.text(r'Valor por pessoa: R$ 12,50'), findsOneWidget);
  });

  testWidgets('finalizar confirma as faltas marcadas e salva', (tester) async {
    final c = await openSummary(tester);
    // Todo mundo começa Presente; Lucas foi marcado como Faltou.
    c.read(playerStatsProvider.notifier).toggleAbsent(3);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Finalizar pelada'));

    expect(find.text('Finalizar a pelada?'), findsOneWidget);
    expect(find.text('1 falta: Lucas.'), findsOneWidget);
    await tap(tester, find.widgetWithText(FilledButton, 'Finalizar'));

    final stats = c.read(playerStatsProvider.notifier);
    expect(stats.of(2).presence, Presence.present);
    expect(stats.of(3).presence, Presence.absent);
    expect(c.read(peladaProvider).finalized, isTrue);
    expect(find.text('Finalizar de novo'), findsOneWidget);
    // Salvou no histórico com a falta do Lucas.
    final saved = history.saved.values.single;
    expect(saved.highlights.absent.map((p) => p.name), ['Lucas']);
    tester.state<ScrollableState>(verticalList).position.jumpTo(0);
    await tester.pumpAndSettle();
    expect(
      find.text('Pelada finalizada e salva no histórico.'),
      findsOneWidget,
    );
  });

  testWidgets('sem faltas, avisa antes de finalizar', (tester) async {
    await openSummary(tester);
    await tap(tester, find.text('Finalizar pelada'));
    expect(find.textContaining('Ninguém está como Faltou'), findsOneWidget);
  });

  testWidgets('desistir na confirmação não finaliza', (tester) async {
    final c = await openSummary(tester);
    await tap(tester, find.text('Finalizar pelada'));
    await tap(tester, find.text('Voltar'));
    expect(c.read(peladaProvider).finalized, isFalse);
  });

  testWidgets('exporta PDF e planilha pelos botões de baixo', (tester) async {
    await openSummary(tester);
    await tap(tester, find.text('Exportar PDF'));
    expect(find.text('Relatório em PDF'), findsOneWidget);
    await tap(tester, find.text('Compartilhar'));
    expect(exporter.calls, ['sharePdf']);

    await tap(tester, find.text('Exportar planilha'));
    await tap(tester, find.text('CSV'));
    expect(exporter.calls, ['sharePdf', 'shareCsv']);
  });

  testWidgets('menu ⋮ exporta sem ir ao Resumo', (tester) async {
    await openSummary(tester);
    await tap(tester, find.text('Times'));
    await tap(tester, find.byTooltip('Mais opções'));
    await tap(tester, find.text('Exportar planilha'));
    await tap(tester, find.text('Excel (XLSX)'));
    expect(exporter.calls, ['shareXlsx']);
  });
}
