import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sorteia_time/app/app.dart';
import 'package:sorteia_time/features/draw/application/draw_controller.dart';
import 'package:sorteia_time/features/match/application/match_alarm.dart';
import 'package:sorteia_time/features/players/application/player_stats_controller.dart';
import 'package:sorteia_time/features/players/domain/player_stats.dart';

import '../../support/finders.dart';
import '../match/fake_match_alarm.dart';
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
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Cola 10 jogadores (J1..J10), sorteia e abre a aba Jogadores.
  Future<ProviderContainer> openPlayers(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          matchAlarmProvider.overrideWithValue(FakeMatchAlarm()),
          fakeHistory(),
        ],
        child: const SorteiaTimeApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText),
      [for (var i = 1; i <= 10; i++) '$i. J$i'].join('\n'),
    );
    await tap(tester, find.text('Continuar'));
    await tap(tester, find.text('Configurar sorteio'));
    await tap(tester, find.text('Sortear'));
    await tap(tester, find.text('Jogadores'));
    return ProviderScope.containerOf(
      tester.element(find.byType(SorteiaTimeApp)),
    );
  }

  /// Linha do jogador, rolando até ela.
  Future<Finder> row(WidgetTester tester, int id) async {
    final finder = find.byKey(ValueKey('player-$id')).hitTestable();
    // Volta ao topo e desce até achar (a linha pode estar acima).
    tester.state<ScrollableState>(verticalList).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(finder, 150, scrollable: verticalList);
    await tester.pumpAndSettle();
    return finder;
  }

  PlayerStats stats(ProviderContainer c, int id) =>
      c.read(playerStatsProvider.notifier).of(id);

  testWidgets('mostra todo mundo separado por time', (tester) async {
    await openPlayers(tester);
    expect(find.text('10 jogadores · 0 pagaram'), findsOneWidget);
    expect(find.text('TIME VERMELHO'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('TIME AMARELO'),
      200,
      scrollable: verticalList,
    );
    expect(find.text('TIME AMARELO'), findsOneWidget);
  });

  testWidgets('toque na bola soma gol, com Desfazer', (tester) async {
    final c = await openPlayers(tester);
    final j1 = await row(tester, 0);

    await tester.tap(
      find.descendant(
        of: j1,
        matching: find.byIcon(Icons.sports_soccer_rounded),
      ),
    );
    await tester.pump();
    expect(stats(c, 0).goals, 1);
    expect(stats(c, 0).presence, Presence.present);
    expect(find.text('Gol do J1!'), findsOneWidget);

    await tester.pumpAndSettle();
    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();
    expect(stats(c, 0).goals, 0);
    expect(stats(c, 0).presence, Presence.present);
  });

  testWidgets('segurar o nome marca falta', (tester) async {
    final c = await openPlayers(tester);
    final j2 = await row(tester, 1);

    await tester.longPress(j2);
    await tester.pumpAndSettle();
    expect(stats(c, 1).presence, Presence.absent);
    expect(find.text('J2 faltou'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('player-1')),
        matching: find.text('FALTOU'),
      ),
      findsOne,
    );
    // Quem faltou fica fora do próximo sorteio.
    expect(c.read(drawPlayersProvider).map((p) => p.id), isNot(contains(1)));
  });

  testWidgets('painel rápido: gol, cartões, pagamento e presença', (
    tester,
  ) async {
    final c = await openPlayers(tester);
    await tap(tester, await row(tester, 2));

    expect(find.text('+1 gol'), findsOneWidget);
    await tap(tester, find.text('+1 gol'));
    await tap(tester, find.text('+1 gol'));
    await tap(tester, find.bySemanticsLabel('Tirar 1 gol'));
    expect(stats(c, 2).goals, 1);

    await tap(tester, find.bySemanticsLabel(RegExp('Dar cartão amarelo')));
    await tap(tester, find.bySemanticsLabel(RegExp('Dar cartão vermelho')));
    expect(stats(c, 2).yellowCards, 1);
    expect(stats(c, 2).redCards, 1);
    await tap(tester, find.text('Tirar 1 vermelho'));
    expect(stats(c, 2).redCards, 0);

    await tap(tester, find.text('Pix'));
    expect(stats(c, 2).payment, Payment.pix);
    await tap(tester, find.text('Dinheiro'));
    expect(stats(c, 2).payment, Payment.cash);

    await tap(tester, find.text('Presente'));
    expect(stats(c, 2).mark, Presence.present);
  });

  testWidgets('quem faltou e ganha gol: pergunta se virou presente', (
    tester,
  ) async {
    final c = await openPlayers(tester);
    c.read(playerStatsProvider.notifier).toggleAbsent(3);
    await tester.pumpAndSettle();
    await tap(tester, await row(tester, 3));

    await tap(tester, find.text('+1 gol'));
    expect(find.text('J4 estava como Faltou'), findsOneWidget);
    await tap(tester, find.text('Marcar presente'));
    expect(stats(c, 3).presence, Presence.present);
    expect(stats(c, 3).goals, 1);
  });

  testWidgets('modo Marcar faltas: só quem for tocado', (tester) async {
    final c = await openPlayers(tester);
    await tap(tester, find.text('Marcar faltas'));
    expect(
      find.text(
        'Toque em quem faltou. Quem você não tocar continua como está.',
      ),
      findsOneWidget,
    );

    await tap(tester, await row(tester, 4));
    await tap(tester, await row(tester, 6));
    expect(c.read(absentIdsProvider), {4, 6});

    // Tocar de novo desfaz.
    await tap(tester, await row(tester, 6));
    expect(c.read(absentIdsProvider), {4});

    await tester.scrollUntilVisible(
      find.text('Pronto'),
      -200,
      scrollable: verticalList,
    );
    await tap(tester, find.text('Pronto'));
    expect(find.text('Marcar faltas'), findsOneWidget);
    tester.state<ScrollableState>(verticalList).position.jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.text('10 jogadores · 0 pagaram · 1 faltou'), findsOneWidget);
  });
}
