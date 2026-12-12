import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sorteia_time/features/draw/application/draw_controller.dart';
import 'package:sorteia_time/features/import_list/application/roster_controller.dart';
import 'package:sorteia_time/features/match/application/match_controller.dart';

void main() {
  late ProviderContainer container;
  MatchController match() => container.read(matchProvider.notifier);
  MatchSession session() => container.read(matchProvider);

  setUp(() {
    container = ProviderContainer();
    container
        .read(rosterProvider.notifier)
        .loadFromText([for (var i = 1; i <= 15; i++) '$i. J$i'].join('\n'));
    // 3 times de 5.
    container.read(drawResultProvider.notifier).draw();
  });
  tearDown(() => container.dispose());

  int firstPlayerOf(int team) =>
      container.read(drawResultProvider)!.teams[team].players.first.id;

  test('gol do jogador soma no placar do time dele', () {
    match().start(0, 1);
    expect(match().addPlayerGoal(firstPlayerOf(0)), isTrue);
    expect(match().addPlayerGoal(firstPlayerOf(1)), isTrue);
    expect(match().addPlayerGoal(firstPlayerOf(0)), isTrue);
    expect(session().current!.goalsA, 2);
    expect(session().current!.goalsB, 1);
  });

  test('gol de quem não está na partida não entra no placar', () {
    match().start(0, 1);
    expect(match().addPlayerGoal(firstPlayerOf(2)), isFalse);
    expect(session().current!.goals, isEmpty);
  });

  test('sem partida rolando, gol não entra no placar', () {
    expect(match().addPlayerGoal(firstPlayerOf(0)), isFalse);
  });

  test('tirar gol do jogador e do time', () {
    match().start(0, 1);
    final p = firstPlayerOf(0);
    match().addPlayerGoal(p);
    match().addTeamGoal(1);
    expect(match().removePlayerGoal(p), isTrue);
    expect(match().removePlayerGoal(p), isFalse);
    final removed = match().removeTeamGoal(1);
    expect(removed, isNotNull);
    expect(removed!.playerId, isNull);
    expect(session().current!.goals, isEmpty);
  });

  test('encerrar guarda a partida e entra na classificação', () {
    match().start(0, 1);
    match().addTeamGoal(0);
    match().finish();
    expect(session().current, isNull);
    expect(session().finished.length, 1);

    final table = container.read(standingsProvider);
    expect(table.first.teamIndex, 0);
    expect(table.first.wins, 1);
  });

  test('começar outra partida encerra a que estava rolando', () {
    match().start(0, 1);
    match().start(1, 2);
    expect(session().finished.length, 1);
    expect(session().current!.teamA, 1);
  });

  test('não começa partida de um time contra ele mesmo', () {
    match().start(1, 1);
    expect(session().current, isNull);
  });

  test('cancelar descarta a partida', () {
    match().start(0, 1);
    match().cancel();
    expect(session().current, isNull);
    expect(session().finished, isEmpty);
  });

  test('sortear de novo mantém as partidas', () {
    match().start(0, 1);
    match().finish();
    container.read(drawResultProvider.notifier).draw();
    expect(session().finished.length, 1);
  });
}
