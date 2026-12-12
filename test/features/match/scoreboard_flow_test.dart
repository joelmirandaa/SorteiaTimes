import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sorteia_time/app/app.dart';
import 'package:sorteia_time/features/draw/application/draw_controller.dart';
import 'package:sorteia_time/features/match/application/match_alarm.dart';
import 'package:sorteia_time/features/match/application/match_controller.dart';
import 'package:sorteia_time/features/match/application/match_timer_controller.dart';
import 'package:sorteia_time/features/match/domain/match_timer.dart';
import 'package:sorteia_time/features/players/application/player_stats_controller.dart';

import 'fake_match_alarm.dart';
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

  Future<ProviderContainer> openGame(WidgetTester tester) async {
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
    await tap(tester, find.text('Jogo'));
    return ProviderScope.containerOf(
      tester.element(find.byType(SorteiaTimeApp)),
    );
  }

  testWidgets('partida com gol de jogador, gol sem autor e encerrar', (
    tester,
  ) async {
    final c = await openGame(tester);
    expect(find.text('Escolha os times'), findsOneWidget);
    expect(find.text('Escolha a cor de cada time.'), findsOneWidget);
    expect(find.text('Time Vermelho × Time Amarelo'), findsOneWidget);

    await tap(tester, find.text('Toque aqui para marcar os gols'));
    expect(find.text('TIME VERMELHO'), findsOneWidget);
    expect(find.text('TIME AMARELO'), findsOneWidget);

    // Gol do Vermelho escolhendo o autor.
    final scorer = c.read(drawResultProvider)!.teams[0].players.first.id;
    await tap(tester, find.bySemanticsLabel('Gol do Time Vermelho'));
    expect(find.text('Quem fez o gol do Time Vermelho?'), findsOneWidget);
    await tap(tester, find.text('J${scorer + 1}'));
    expect(c.read(matchProvider).current!.goalsA, 1);
    expect(c.read(playerStatsProvider.notifier).of(scorer).goals, 1);
    expect(find.text('Gol do J${scorer + 1}!'), findsOneWidget);

    // Gol sem autor do Amarelo.
    await tap(tester, find.bySemanticsLabel('Gol do Time Amarelo'));
    await tap(tester, find.text('Gol sem autor'));
    expect(c.read(matchProvider).current!.goalsB, 1);

    // Tirar o gol do Vermelho desconta do jogador.
    await tap(tester, find.byTooltip('Tirar gol do Time Vermelho'));
    expect(c.read(matchProvider).current!.goalsA, 0);
    expect(c.read(playerStatsProvider.notifier).of(scorer).goals, 0);

    await tap(tester, find.text('Encerrar partida'));
    expect(c.read(matchProvider).finished.length, 1);
    expect(find.text('1 partida encerrada'), findsOneWidget);
    expect(find.text('0 × 1'), findsOneWidget);
  });

  testWidgets('escolhe outros times para a partida', (tester) async {
    final c = await openGame(tester);
    // Só 2 times no sorteio de 10: não tem azul.
    expect(find.bySemanticsLabel('Time B: Time Azul'), findsNothing);
    await tap(tester, find.bySemanticsLabel('Time A: Time Amarelo'));
    await tap(tester, find.bySemanticsLabel('Time B: Time Vermelho'));
    expect(find.text('Time Amarelo × Time Vermelho'), findsOneWidget);
    await tap(tester, find.text('Toque aqui para marcar os gols'));
    expect(c.read(matchProvider).current!.teamA, 1);
    expect(c.read(matchProvider).current!.teamB, 0);
  });

  testWidgets('dá cartão pela tela de jogo', (tester) async {
    final c = await openGame(tester);
    await tap(tester, find.text('Toque aqui para marcar os gols'));

    final teams = c.read(drawResultProvider)!.teams;
    final red = teams[0].players.first.id;
    final yellow = teams[1].players.first.id;

    await tap(tester, find.text('Dar cartão'));
    expect(find.text('Cartão para quem?'), findsOneWidget);
    await tap(
      tester,
      find.bySemanticsLabel('Cartão vermelho para J${red + 1}'),
    );
    expect(c.read(playerStatsProvider.notifier).of(red).redCards, 1);

    // Troca para o outro time da partida.
    await tap(tester, find.text('Dar cartão'));
    await tap(tester, find.bySemanticsLabel('Time Amarelo'));
    await tap(
      tester,
      find.bySemanticsLabel('Cartão amarelo para J${yellow + 1}'),
    );
    expect(c.read(playerStatsProvider.notifier).of(yellow).yellowCards, 1);
  });

  testWidgets('encerrar a partida para o cronômetro', (tester) async {
    final c = await openGame(tester);
    await tap(tester, find.text('Toque aqui para marcar os gols'));
    await tester.ensureVisible(find.text('Encerrar partida'));
    await tester.pumpAndSettle();

    c.read(matchTimerProvider.notifier).start();
    await tester.pump();
    expect(c.read(matchTimerProvider).status, TimerStatus.running);

    await tester.tap(find.text('Encerrar partida'));
    await tester.pump();
    expect(c.read(matchTimerProvider).status, TimerStatus.paused);
    expect(c.read(matchProvider).finished.length, 1);
    await tester.pumpAndSettle();
    expect(find.text('Reiniciar'), findsOneWidget);
  });
}
